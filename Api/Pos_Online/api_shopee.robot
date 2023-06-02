*** Settings ***
Resource          ../api_access.robot
Resource          ../api_shopee.robot
Resource          api_pos.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py

*** Variables ***
${endpoint_shopee_webhook_update_stt}               /api/webhookshopee
${endpoint_oders_get}                               /orders/get
${shopee_shop}                                      Platform SANDBOX 3218 240f8e7da4611a92a8f6
${endpoint_cancel_oder_raw}                         /orders/{}/cancel
${endpoint_get_order}                               api/v1/orders/detail
${endpoint_make_return_order}                       /api/v1/returns/make-return-order
${endpoint_get_return_order}                        /api/v1/returns/get

*** Keywords ***
Click xác nhận đơn hỏa tốc tại tab chưa xử lý
    [Arguments]     ${order_id}
    ${address_id}    Lấy thông tin hãng vận chuyển     ${order_id}
    ${path}    set variable     /logistics/shopee/update_shipping_order
    ${retailer_id}    get retailerid
    ${user_id}     get user id
    # GET req
    ${body}    set variable     {"shopId":${shopee_api_shop_id},"orderId":"${order_id}","pickUp":{"addressId":${address_id}[0]}}
    ${retail_object}    set variable     {"code":"${RETAILER_NAME}","id":${retailer_id},"branch_id":${BRANCH_ID},"user_id":${user_id},"user_name":"admin","zone_id":1}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    ...     origin=${fb_pos_web_url}     retail_object=${retail_object}
    Create Session    lolo1    ${endpoint_kvpos_oders}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post request     lolo1    ${path}     headers=${headers}    data=${body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy tất cả danh sách hàng hóa lỗi sàn shopee
    ${path}    set variable     /omnichannel/getChannelProductSyncError?channelIds=&top=20&skip=0&channelType=2&ErrorType=&ProductSearchTerm=
    # GET req
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get request     lolo1    ${path}     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lọc hàng hóa theo trạng thái sàn shopee
    [Documentation]     Tất cả = all,    Đã liên kết thì IsConnected=true, chưa liên kết    IsConnected=false
    [Arguments]    ${shopee_name}    ${trang_thai_lien_ket}    # ${trang_thai_lien_ket} = true hoặc false
    ${channel_id}    ${none}    get shopee channel id and identitykey id thr api     ${shopee_name}
    ${path_1}    set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=2&IsConnected=${trang_thai_lien_ket}
    ${path_2}    set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=2
    ${path}    set variable if     '${trang_thai_lien_ket}'!='all'      ${path_1}      ${path_2}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Hủy kết nối giữa hh sàn Shopee và Kv nếu có
    [Arguments]     ${shopee_name}    ${sku_hh_san}
    ${resp}    Lấy thông tin hàng hóa sàn shopee tại KV    ${shopee_name}    ${sku_hh_san}
    ${check}    run keyword and return status     should contain     ${resp.text}    "KvProductSku":""
    run keyword if     '${check}'=='False'    Xóa liên kết hàng hóa pos     ${shopee_name}    ${sku_hh_san}

Liên kết hàng hóa sàn và Kv pos bằng item id
    [Arguments]     ${shopee_name}    ${item_id}     ${ma_hh_kv}
    #lấy thông tin KV
    ${retailer_id}    get retailerid
    ${channel_id}    ${none}    get shopee channel id and identitykey id thr api     ${shopee_name}
    #lấy thông tin hh sàn
    ${resp}    Lấy thông tin hàng hóa sàn shopee tại KV    ${shopee_name}     ${item_id}
    ${sku_sp}    set variable     ${resp.json()['Data'][0]['ItemSku']}
    ${item_name}    set variable     ${resp.json()['Data'][0]['ItemName']}
    ${id_map}    set variable     ${resp.json()['Data'][0]['Id']}
    #get tt hh KV
    ${pr_inf}    get product kv info thr api     ${ma_hh_kv}
    ${kv_pr_id}     set variable     ${pr_inf.json()['Data'][1]['ProductId']}
    ${kv_pr_name}     set variable     ${pr_inf.json()['Data'][1]['FullName']}
    # post
    ${data}    set variable    {"ChannelProduct":{"BasePrice":0,"Price":0,"OnHand":0,"OnOrder":0,"Reserved":0,"EditChannelUrl":"https://banhang.shopee.vn/portal/product/${item_id}","Id":"${id_map}","ItemId":"${item_id}","ItemName":"${item_name}","ItemSku":"${sku_sp}","ItemImages":["https://cf.shopee.vn/file/9fe85e9505b7ceca90ca4e1be8c0a62b","https://cf.shopee.vn/file/e8b0cd19f57eff656252e49910961cd4"],"ParentItemId":"${item_id}","ChannelType":2,"Type":1,"RetailerId":${retailer_id},"RetailerCode":"${RETAILER_NAME}","BranchId":${branch_id},"ChannelId":${channel_id},"IsConnected":false,"KvProductId":${kv_pr_id},"KvProductSku":"${ma_hh_kv}","ErrorMessage":"","Status":"UNLIST","ItemIdText":"ID: ${item_id}","ItemSkuText":"SKU: ${sku_sp}","platformProductUrl":"https://banhang.shopee.vn/portal/product/${item_id}","kvProductUrl":"${web_url}Products?Code=","isLoading":false,"outputClass":"","KvProductFullName":"${kv_pr_name}"}}
    log    ${data}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /omnichannel/addproductandmapping      headers=${headers}    data=${data}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    #check kq:
    ${resp}    Lấy thông tin hàng hóa sàn shopee tại KV    ${shopee_name}     ${sku_sp}
    ${check}    should contain     ${resp.text}    "KvProductSku":"${ma_hh_kv}"

Xóa liên kết hàng hóa pos
    [Arguments]    ${shopee_name}    ${sku_sp}    ${item_id_2}=no
    Lấy thông tin cấu hình thiết lập     shopee
    Tùy chỉnh đồng bộ mapping hàng hóa     shopee    ${False}
    ${channel_id}    ${none}    get shopee channel id and identitykey id thr api     ${shopee_name}
    # lấy thông tin hh sàn
    ${resp}    Lấy thông tin hàng hóa sàn shopee tại KV    ${shopee_name}     ${sku_sp}
    ${kv_pr_id}    set variable     ${resp.json()['Data'][0]['KvProductId']}
    ${ma_hh_kv}    set variable     ${resp.json()['Data'][0]['KvProductSku']}
    ${item_id_1}    set variable     ${resp.json()['Data'][0]['ItemId']}
    ${item_id}    set variable if     '${item_id_2}'!='no'    ${item_id_2}     ${item_id_1}
    # post req
    ${data}    set variable    {"ChannelId":${channel_id},"KvProductId":${kv_pr_id},"ChannelProductId":"${item_id}"}
    log    ${data}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /omnichannel/deleteProductMapping      headers=${headers}    data=${data}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    #check kq:
    ${resp}    Lấy thông tin hàng hóa sàn shopee tại KV    ${shopee_name}     ${sku_sp}
    ${check}    should contain     ${resp.text}    "KvProductSku":""
    log to console     đã xóa liên kết hh ${sku_sp} sàn và hh ${ma_hh_kv} trên KV

Liên kết hàng hóa sàn và Kv pos 1 -1
    [Arguments]     ${shopee_name}    ${sku_sp}     ${ma_hh_kv}
    #lấy thông tin KV
    ${retailer_id}    get retailerid
    ${channel_id}    ${none}    get shopee channel id and identitykey id thr api     ${shopee_name}
    #lấy thông tin hh sàn
    ${resp}    Lấy thông tin hàng hóa sàn shopee tại KV    ${shopee_name}     ${sku_sp}
    ${check}    run keyword and return status     should contain     ${resp.text}    "KvProductId":0
    run keyword if     '${check}'=='False'        Xóa mapping HH Shopee bằng sản phẩm trên sàn    ${shopee_name}    ${sku_sp}
    ${item_id}    set variable     ${resp.json()['Data'][0]['ItemId']}
    ${item_name}    set variable     ${resp.json()['Data'][0]['ItemName']}
    ${id_map}    set variable     ${resp.json()['Data'][0]['Id']}
    #get tt hh KV
    ${pr_inf}    get product kv info thr api     ${ma_hh_kv}
    ${kv_pr_id}     set variable     ${pr_inf.json()['Data'][1]['ProductId']}
    ${kv_pr_name}     set variable     ${pr_inf.json()['Data'][1]['FullName']}
    # post
    ${data}    set variable    {"ChannelProduct":{"BasePrice":0,"Price":0,"OnHand":0,"OnOrder":0,"Reserved":0,"EditChannelUrl":"https://banhang.shopee.vn/portal/product/${item_id}","Id":"${id_map}","ItemId":"${item_id}","ItemName":"${item_name}","ItemSku":"${sku_sp}","ItemImages":["https://cf.shopee.vn/file/9fe85e9505b7ceca90ca4e1be8c0a62b","https://cf.shopee.vn/file/e8b0cd19f57eff656252e49910961cd4"],"ParentItemId":"${item_id}","ChannelType":2,"Type":1,"RetailerId":${retailer_id},"RetailerCode":"${RETAILER_NAME}","BranchId":${branch_id},"ChannelId":${channel_id},"IsConnected":false,"KvProductId":${kv_pr_id},"KvProductSku":"${ma_hh_kv}","ErrorMessage":"","Status":"UNLIST","ItemIdText":"ID: ${item_id}","ItemSkuText":"SKU: ${sku_sp}","platformProductUrl":"https://banhang.shopee.vn/portal/product/${item_id}","kvProductUrl":"${web_url}Products?Code=","isLoading":false,"outputClass":"","KvProductFullName":"${kv_pr_name}"}}
    log    ${data}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /omnichannel/addproductandmapping      headers=${headers}    data=${data}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    #check kq:
    ${resp}    Lấy thông tin hàng hóa sàn shopee tại KV    ${shopee_name}     ${sku_sp}
    should contain     ${resp.text}    "KvProductSku":"${ma_hh_kv}"

Lấy thông tin hàng hóa sàn shopee tại KV
    [Arguments]     ${shopee_name}    ${sku_sp}
    ${channel_id}    ${none}    get shopee channel id and identitykey id thr api     ${shopee_name}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=2&$top=10&$skip=0&ItemSku=${sku_sp}     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

In phiếu giao cho đơn hàng shopee
    [Documentation]     iN PHIẾU Giao 1 đơn hàng in phiếu giao phải in với đơn có Tracking no (dưới thông tin vận chuyển có Tracking no) => ko thì sẽ báo lỗi 412
    [Arguments]     ${ma_don_hang}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    /orders/airway-bills-v2?orderIds=${ma_don_hang}&platform=ShopeeOrder&airwayBillType=THERMAL_AIR_WAYBILL      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200

In phiếu giao hàng loạt cho đơn hàng shopee
    [Documentation]     iN PHIẾU Giao nhiều đơn hàng, in phiếu giao phải in với đơn có Tracking no (dưới thông tin vận chuyển có Tracking no) => ko thì sẽ báo lỗi 412
    [Arguments]     @{ma_don_hang}
    @{encode_orderID}    create list
    FOR     ${i}    IN    @{ma_don_hang}
        run keyword if     '${i}'=='${ma_don_hang}[0]'    append to list     ${encode_orderID}    ${i}
        ...    ELSE    append to list     ${encode_orderID}    %2C${i}
    END
    Log    ${encode_orderID}
    ${encode_orderID}    Convert List to String       ${encode_orderID}
    ${encode_orderID}    remove string      ${encode_orderID}     ,
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    /orders/airway-bills-v2?orderIds=${encode_orderID}&platform=ShopeeOrder&airwayBillType=THERMAL_AIR_WAYBILL     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200

Click sẵn sàng giao với một đơn shopee
    [Documentation]     áp dụng với đơn đã xử lý ở trạng thái chưa sẵn sàng giao
    [Arguments]    ${ma_don_hang}
    ${resp}    Tìm đơn đặt hàng theo tab     ${ma_don_hang}      processed     order_process=1
    ${ship_id}    set variable      ${resp.json()['orders'][0]['_id']}
    ${body}    set variable      {"OrderProcess":2}     #    OrderProcess=2 đã sẵn sàng giao
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Put Request    lolo1    /orders/${ship_id}      headers=${headers}    data=${body}
    Should Be Equal As Strings    ${resp1.status_code}    200
    Log    ${resp1.text}
#    should contain      ${resp1.text}    "message":"OK"

Click Hủy đơn trên tab Đơn hủy
    [Documentation]     ${yes_no}=ACCEPT : Đồng ý hủy đơn,    ${yes_no}=REJECT    Không đồng ý hủy đơn
    [Arguments]    ${ma_don_hang}     ${yes_no}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${body}    set variable     {"shopId":${shopee_api_shop_id},"platform":"ShopeeOrder","operation":"${yes_no}"}
    ${resp1}=    Post Request    lolo1    /orders/${ma_don_hang}/buyer-cancellation     headers=${headers}    data=${body}
    Log    ${resp1.text}
    should contain     ${resp1.text}    "message":"OK"
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Click xác nhận đơn trả hàng hoàn tiền
    [Arguments]    ${returnsn}    # returnsn KHÔNG phải mã đơn hàng, mà là id đơn hàng hoàn trả
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
#    ${data}    set variable    shopId=${shopee_api_shop_id}&platform=ShopeeOrder
    ${resp1}=    Post Request    lolo1    /returns/${returnsn}/confirm?shopId=${shopee_api_shop_id}&platform=ShopeeOrder      headers=${headers}    #data=${data}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    should contain       ${resp1.text}     "message":"OK"

Lấy thông tin hãng vận chuyển
    [Arguments]     ${ma_don_hang}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    /logistics/shopee/init_info?shopId=${shopee_api_shop_id}&orderId=${ma_don_hang}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${address_id}    set variable     ${resp1.json()['pickup']['address_list'][0]['address_id']}
    ${pickup_time_id}    set variable      ${resp1.json()['pickup']['address_list'][0]['time_slot_list'][0]['pickup_time_id']}    #     [pickup_time_id]}
    [Return]     ${address_id}    ${pickup_time_id}

Click Xác nhận đơn hàng loạt bằng API
    [Documentation]      Giao hàng loạt nhiều  đơn hàng thành công.    ${phuong_thuc_giao} = 0 <=> Hãng VC đến lấy hàng    hoặc    ${phuong_thuc_giao} != 0 <=> Tự mang hàng đến bưu cục
    ...     Chỉ dùng với đơn shopee
    [Arguments]     ${phuong_thuc_giao}   @{ma_don_hang}
    ### Get thông tin giao hàng, hãng vận chuyển, thời gian
    ${address_id}   ${pickup_time_id}     run keyword if     '${phuong_thuc_giao}'=='0'    Lấy thông tin hãng vận chuyển      ${ma_don_hang[0]}
    ##### click button nhận đơn
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data}    create list
    FOR    ${i}    IN     @{ma_don_hang}
        ${data_1}    set variable if    '${phuong_thuc_giao}'=='0'     {"shopId":${shopee_api_shop_id},"orderId":"${i}","addressId":${address_id},"branchIdNeeded":true,"pickUpTimeId":"${pickup_time_id}"}
        ${data_2}    set variable if    '${phuong_thuc_giao}'!='0'     {"shopId":${shopee_api_shop_id},"orderId":"${i}","addressId":113824092,"branchIdNeeded":true,"pickUpTimeId":"${pickup_time_id}"}
        run keyword if      '${phuong_thuc_giao}'=='0'     append to list    ${data}    ${data_1}
        ...    ELSE     append to list    ${data}    ${data_2}
    END
    ${data}    convert list to string     ${data}
    log     ${data}
    #####
    ${body}    Set Variable if    '${phuong_thuc_giao}'=='0'     {"orders":[${data}],"pickUp":1,"dropOff":0}     {"orders":[${data}],"pickUp":0,"dropOff":1}
    Log    ${body}
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /logistics/shopee/bulk-init   data=${body}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Huỷ đơn hàng sàn shopee qua API
    [Documentation]     cancelReason = UNDELIVERABLE_AREA (Khu vực không thể giao hàng) hoặc cancelReason":"OUT_OF_STOCK" (hết hàng)
    ...    mặc định để hết hàng. Huỷ đơn hàng sẽ xoá đơn hàng trên danh sách chưa xử lý
    [Arguments]     ${ordersn}     ${item_sku}    ${input_shopee}=${shopee_shop}    ${cancelReason}=OUT_OF_STOCK    # ex: ordersn= KOL1644312720297
    Get BearerToken as suite variable    admin
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${endpoint_cancel_oder}     replace string using regexp    ${endpoint_cancel_oder_raw}    {}    ${ordersn}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${get_item_id}   ${get_parent_item_id}     ${get_item_sku}    Get item id, parent item id and item sku in Shopee by Shopee Product Sku thr API    ${input_shopee}    ${item_sku}
    ${data_cancel_oder}    Set Variable    {"orderId":"${ordersn}","shopId":${get_identitykey_id},"platform":"ShopeeOrder","cancelReason":"${cancelReason}","itemId":${get_item_id},"variationId":0}
    Log    ${data_cancel_oder}
    Create Session    lolo1    ${endpoint_kvpos_oders}   timeout=${timeout}     max_retries=${max_retries}    verify=True
    ${resp1}=    Post Request    lolo1    ${endpoint_cancel_oder}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    log to console     Đơn hàng '${ordersn}' đã được huỷ thành công vì ${cancelReason}
    [Return]    ${resp1.json()}

Tạo đơn hàng sàn Shopee Pos Online
    [Documentation]    Để tạo đơn nhà bán tự giao thêm 2 trường [ "shipping_carrier": "Người bán tự vận chuyển", "checkout_shipping_carrier": "null" ]     vào sau buyerUsername
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    ${tracking_No}=${EMPTY}
    #Chuyển bị data 'thông tin người dùng'
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${ten_kh}       catenate    AUTO_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    # Tạo đơn đặt hàng mới
    ${length}     Get Length    ${list_sku_san_pham}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
        ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${input_shopee}     ${list_sku_san_pham[${index}]}
        ${get_item_id}     set variable    ${resp.json()['Data'][0]['ItemId']}
        ${get_parent_item_id}     set variable    ${resp.json()['Data'][0]['ParentItemId']}
        ${get_item_sku}         set variable        ${resp.json()['Data'][0]['ItemSku']}
        ${item_name}    set variable                ${resp.json()['Data'][0]['ItemName']}
        IF     '${get_item_id}'=='${get_parent_item_id}'
            Append To List     ${data_item}     { "itemId": ${get_item_id}, "itemSku": "${get_item_sku}", "itemName": "${item_name}", "variationOriginalPrice": ${list_gia_san_pham[${index}]}, "variationQuantityPurchased": ${list_so_luong_san_pham[${index}]} }
        ELSE
            Append To List     ${data_item}     {"itemId":${get_parent_item_id},"itemSku":"${get_item_sku}", "itemName": "${item_name}","variationId":${get_item_id}, "variationSku":"${get_item_sku}","variationOriginalPrice": ${list_gia_san_pham[${index}]},"variationQuantityPurchased": ${list_so_luong_san_pham[${index}]}}
        END
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}         Catenate    { "recipientAddress": { "name": "${ten_kh}", "phone": "${dien_thoai}", "city": "${dia_chi}", "district": "${phuong_xa}", "state": "${dia_chi}", "fullAddress": "${dia_chi}" }, "messageToSeller": "${phuong_xa}", "note": "${phuong_xa}", "orderItems": [${data_item}], "trackingNo": "${trackingNo}", "buyerUsername": "${ten_kh}", "shopId": ${get_identitykey_id} }
    Log    ${data}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${endpoint_shopee_tool}   verify=True   timeout=${timeout}     max_retries=${max_retries}     verify=True
    ${resp}=    Post Request    lolo    ${endpoint_shopee_create_order}   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    201
    #lấy ra orderSn và Cập nhật trạng thái đơn hàng
    ${get_ma_dh_shopee}      Get data from response json     ${resp.json()}      $..orderSn
    Cập nhật trạng thái đơn hàng    ${get_ma_dh_shopee}     ${order_Status}
    # bắn đơn hàng qua webhook
    Post Webhook trạng thái đơn     ${input_shopee}    ${get_ma_dh_shopee}     ${order_Status}
    ${info}    create dictionary
    ...    ten_kh=${ten_kh}
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_shopee=${get_ma_dh_shopee}
    ...    item_id=${get_item_id}
    log to console    Đơn hàng có OrderSN '${get_ma_dh_shopee}' đã được tạo thành công
    [Return]    ${info}

Tạo đơn hàng Hỏa tốc sàn Shopee Pos Online
    [Documentation]    Để tạo đơn nhà bán tự giao thêm 2 trường [ "shipping_carrier": "Người bán tự vận chuyển", "checkout_shipping_carrier": "null" ]     vào sau buyerUsername
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    #Chuyển bị data 'thông tin người dùng'
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${ten_kh}       catenate    AUTO hỏa tốc ${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    # Tạo đơn đặt hàng mới
    ${length}     Get Length    ${list_sku_san_pham}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
        ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${input_shopee}     ${list_sku_san_pham[${index}]}
        ${get_item_id}     set variable    ${resp.json()['Data'][0]['ItemId']}
        ${get_parent_item_id}     set variable    ${resp.json()['Data'][0]['ParentItemId']}
        ${get_item_sku}         set variable        ${resp.json()['Data'][0]['ItemSku']}
        ${item_name}    set variable                ${resp.json()['Data'][0]['ItemName']}
        IF     '${get_item_id}'=='${get_parent_item_id}'
            Append To List     ${data_item}     { "itemId": ${get_item_id}, "itemSku": "${get_item_sku}", "itemName": "${item_name}", "variationOriginalPrice": ${list_gia_san_pham[${index}]}, "variationQuantityPurchased": ${list_so_luong_san_pham[${index}]} }
        ELSE
            Append To List     ${data_item}     {"itemId":${get_parent_item_id},"itemSku":"${get_item_sku}", "itemName": "${item_name}","variationId":${get_item_id}, "variationSku":"${get_item_sku}","variationOriginalPrice": ${list_gia_san_pham[${index}]},"variationQuantityPurchased": ${list_so_luong_san_pham[${index}]}}
        END
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
#    ${data}         Catenate    { "recipientAddress": { "name": "${ten_kh}", "phone": "${dien_thoai}", "city": "${dia_chi}", "district": "${phuong_xa}", "state": "${dia_chi}", "fullAddress": "${dia_chi}" }, "messageToSeller": "${phuong_xa}", "note": "${phuong_xa}", "orderItems": [${data_item}], "orderStatus":"RETRY_SHIP", "checkout_shipping_carrier":"Hỏa Tốc", "trackingNo":"", "buyerUsername": "${ten_kh}", "shopId": ${get_identitykey_id} }
    ${data}         Catenate    { "recipientAddress": { "name": "${ten_kh}", "phone": "${dien_thoai}", "city": "${dia_chi}", "district": "${phuong_xa}", "state": "${dia_chi}", "fullAddress": "${dia_chi}" }, "messageToSeller": "gửi hàng phải đúng phân loại, k thì không nhận hàng", "note": "Maiores molestiae autem ut.","orderItems": [${data_item}], "trackingNo": "", "buyerUsername": "${ten_kh}", "shopId": "${get_identitykey_id}", "orderStatus": "RETRY_SHIP", "checkout_shipping_carrier": "Hỏa Tốc" }
    Log    ${data}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${endpoint_shopee_tool}   verify=True   timeout=${timeout}     max_retries=${max_retries}     verify=True
    ${resp}=    Post Request    lolo    ${endpoint_shopee_create_order}   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    201
    #lấy ra orderSn và Cập nhật trạng thái đơn hàng
    ${get_ma_dh_shopee}      Get data from response json     ${resp.json()}      $..orderSn
#    Cập nhật trạng thái đơn hàng    ${get_ma_dh_shopee}     ${order_Status}
     ###bắn đơn hàng qua webhook
    Post Webhook trạng thái đơn     ${input_shopee}    ${get_ma_dh_shopee}     ${order_Status}
    ${info}    create dictionary
    ...    ten_kh=${ten_kh}
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_shopee=${get_ma_dh_shopee}
    ...    item_id=${get_item_id}
    log to console    Đơn hàng có OrderSN '${get_ma_dh_shopee}' đã được tạo thành công
    [Return]    ${info}

Tạo đơn hàng return sàn Shopee Pos Online
    [Documentation]    6. TRẢ HÀNG HOÀN TIỀN     Hiển thị trạng thái của yêu cầu:
        ...     status= REQUESTED: Yêu cầu chờ xử lý            status = ACCEPTED = Yêu cầu đã được chấp nhận
        ...         status = CANCELLED = Yêu cầu đã hủy     status = JUDGING = Yêu cầu đang được đánh giá      status = REFUND_PAID = Hoàn tiền thành công
        ...         status =  CLOSED = Đóng     status =  PROCESSING = Đang xử lý      status = SELLER_DISPUTE = Tranh chấp bên bán
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${return_stt}       ${tracking_No}=${EMPTY}
    ${info}     Tạo đơn hàng sàn Shopee Pos Online          ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}    READY_TO_SHIP    tracking_No=885
    ${order_sn}     get from dictionary    ${info}     ma_dh_shopee
    ${item_id}              get from dictionary    ${info}     item_id
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    Cập nhật trạng thái đơn hàng                                    ${order_sn}         SHIPPED
    Kiểm tra đơn hàng trong DS Đang giao                            ${order_sn}
    #######Tạo return-order
    ${length}     Get Length    ${list_sku_san_pham}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
        ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${input_shopee}     ${list_sku_san_pham[${index}]}
        ${get_item_id}     set variable    ${resp.json()['Data'][0]['ItemId']}
        ${get_parent_item_id}     set variable    ${resp.json()['Data'][0]['ParentItemId']}
        ${get_item_sku}         set variable        ${resp.json()['Data'][0]['ItemSku']}
        ${item_name}    set variable                ${resp.json()['Data'][0]['ItemName']}
        IF     '${get_item_id}'=='${get_parent_item_id}'
            Append To List     ${data_item}     { "item_id": ${get_item_id}, "item_sku": "${get_item_sku}", "name": "${item_name}", "variation_original_price": ${list_gia_san_pham[${index}]}, "variation_quantity_purchased": ${list_so_luong_san_pham[${index}]} }
        ELSE
            Append To List     ${data_item}     {"item_id":${get_parent_item_id},"item_sku":"${get_item_sku}", "name": "${item_name}","variationId":${get_item_id}, "variationSku":"${get_item_sku}","variation_original_price": "${list_gia_san_pham[${index}]}","variation_quantity_purchased": "${list_so_luong_san_pham[${index}]}"}
        END
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${time}    get time
    ${due_date}    add time to date    ${time}    3days
    ${due_date}     convert date    ${due_date}       result_format=%d.%m.%Y
    ${due_date}     convert date string to timestamp     ${due_date}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}         Catenate    { "images": [ "https://cf.shopee.vn/file/e0008eeb69cab320f013026572088f2d_tn", "https://cf.shopee.vn/file/d72167ca4b6b3754804203660b0c42f3_tn" ], "reason": "DIFFERENT_DESCRIPTION", "text_reason": "REQUESTED by auto test", "items": [${data_item}], "user": { "username": "${ten_kh}", "email": "", "portrait": "" }, "refund_amount": ${list_gia_san_pham[${index}]}, "tracking_number": "", "ordersn": "${order_sn}", "shopid": ${shopee_api_shop_id}, "dispute_reason": "OTHER", "due_date": ${due_date}, "dispute_text_reason": "REQUESTED", "needs_logistics": false, "amount_before_discount": 0, "status": "${return_stt}" }
    Log    ${data}
    Create Session    lolo1    ${endpoint_shopee_tool}   timeout=${timeout}     max_retries=${max_retries}     verify=True
    ${headers}    Create Dictionary    Content-Type=application/json
    ${resp1}=    Post Request    lolo1    /api/v1/returns/make-return-order     data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    Post Webhook trạng thái đơn                                     ${shopee_shop}      ${order_sn}          READY_TO_SHIP
    [Return]     ${order_sn}

Tạo > 2 đơn trả hàng hoàn tiền
    [Documentation]    6. TRẢ HÀNG HOÀN TIỀN     Hiển thị trạng thái của yêu cầu:
        ...     status= REQUESTED: Yêu cầu chờ xử lý            status = ACCEPTED = Yêu cầu đã được chấp nhận
        ...         status = CANCELLED = Yêu cầu đã hủy     status = JUDGING = Yêu cầu đang được đánh giá      status = REFUND_PAID = Hoàn tiền thành công
        ...         status =  CLOSED = Đóng     status =  PROCESSING = Đang xử lý      status = SELLER_DISPUTE = Tranh chấp bên bán
    [Arguments]    ${so_luong_don}    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${return_stt}       ${tracking_No}=${EMPTY}
    log     ${so_luong_don}
    @{list_order_id}    create list
    @{list_ten_kh}    create list
    @{list_dien_thoai}    create list
    @{list_dia_chi}    create list
    @{list_phuong_xa}    create list
    FOR    ${i}    IN RANGE    ${so_luong_don}
        ${info}     Tạo đơn hàng sàn Shopee Pos Online          ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}    READY_TO_SHIP    tracking_No=885
        Cập nhật trạng thái đơn hàng                                    ${info.ma_dh_shopee}         SHIPPED
        append to list    ${list_order_id}      ${info.ma_dh_shopee}
        append to list    ${list_ten_kh}      ${info.ten_kh}
        append to list    ${list_dien_thoai}      ${info.dien_thoai}
        append to list    ${list_dia_chi}      ${info.dia_chi}
        append to list    ${list_phuong_xa}      ${info.phuong_xa}
    END
    #chờ đến khi đơn về tab đang giao
    FOR    ${i}    IN RANGE    ${so_luong_don}
        Kiểm tra đơn hàng trong DS Đang giao                            ${list_order_id[${i}]}
    END
    #######Tạo return-order
    ${length}     Get Length    ${list_sku_san_pham}
    FOR    ${i}    IN RANGE    ${so_luong_don}
        ${data_item}      Create List
        FOR    ${j}      IN RANGE    ${length}
            ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${input_shopee}     ${list_sku_san_pham[${j}]}
            ${get_item_id}     set variable    ${resp.json()['Data'][0]['ItemId']}
            ${get_parent_item_id}     set variable    ${resp.json()['Data'][0]['ParentItemId']}
            ${get_item_sku}         set variable        ${resp.json()['Data'][0]['ItemSku']}
            ${item_name}    set variable                ${resp.json()['Data'][0]['ItemName']}
            IF     '${get_item_id}'=='${get_parent_item_id}'
                Append To List     ${data_item}     { "item_id": ${get_item_id}, "item_sku": "${get_item_sku}", "name": "${item_name}", "variation_original_price": ${list_gia_san_pham[${j}]}, "variation_quantity_purchased": ${list_so_luong_san_pham[${j}]} }
            ELSE
                Append To List     ${data_item}     {"item_id":${get_parent_item_id},"item_sku":"${get_item_sku}", "name": "${item_name}","variationId":${get_item_id}, "variationSku":"${get_item_sku}","variation_original_price": "${list_gia_san_pham[${j}]}","variation_quantity_purchased": "${list_so_luong_san_pham[${j}]}"}
            END
        END
        Log     ${data_item}
        ${data_item}    Convert List to String    ${data_item}
        ${time}    get time
        ${due_date}    add time to date    ${time}    3days
        ${due_date}     convert date    ${due_date}       result_format=%d.%m.%Y
        ${due_date}     convert date string to timestamp     ${due_date}
        ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
        ${data}         Catenate    { "images": [ "https://cf.shopee.vn/file/e0008eeb69cab320f013026572088f2d_tn", "https://cf.shopee.vn/file/d72167ca4b6b3754804203660b0c42f3_tn" ], "reason": "DIFFERENT_DESCRIPTION", "text_reason": "REQUESTED by auto test", "items": [${data_item}], "user": { "username": "${list_ten_kh[${i}]}", "email": "", "portrait": "" }, "refund_amount": ${list_gia_san_pham[0]}, "tracking_number": "", "ordersn": "${list_order_id[${i}]}", "shopid": ${shopee_api_shop_id}, "dispute_reason": "OTHER", "due_date": ${due_date}, "dispute_text_reason": "REQUESTED", "needs_logistics": false, "amount_before_discount": 0, "status": "${return_stt}" }
        Log    ${data}
        Create Session    lolo1    ${endpoint_shopee_tool}   timeout=${timeout}     max_retries=${max_retries}     verify=True
        ${headers}    Create Dictionary    Content-Type=application/json
        ${resp1}=    Post Request    lolo1    /api/v1/returns/make-return-order     data=${data}    headers=${headers}
        Log    ${resp1.request.body}
        Log    ${resp1.json()}
        log    ${resp1.status_code}
        Should Be Equal As Strings    ${resp1.status_code}    200
        Post Webhook trạng thái đơn                                     ${shopee_shop}      ${list_order_id[${i}]}          READY_TO_SHIP
    END
    [Return]     ${list_order_id}

Lấy danh sách đơn hàng hoàn trả
    [Arguments]           ${shopee_api_partner_id}=13830752267
    ${date} =      Get Current Date
    ${createTime}     subtract time from date      ${date}    2 days
    ${createTime} =      Convert Date	${createTime}     	epoch
    ${timestamp} =      Convert Date	${date}     	epoch
    ${headers}    Create Dictionary    Content-Type=application/json
    ${data}    Set Variable    {"pagination_offset": 0, "pagination_entries_per_page": 20, "create_time_from": ${createTime}, "create_time_to": ${timestamp}, "timestamp": ${timestamp}, "shopid": ${shopee_api_shop_id}, "partner_id": ${shopee_api_partner_id} }
    Log    ${data}
    Create Session    lolo1    ${endpoint_shopee_tool}   timeout=${timeout}     max_retries=${max_retries}    verify=True
    ${resp1}=    Post Request    lolo1    ${endpoint_get_return_order}     data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Cập nhật trạng thái đơn hàng
    [Documentation]     1. CHƯA XỬ LÝ: order_status = READY_TO_SHIP  tracking_no =rỗng
    ...    2. ĐÃ XỬ LÝ : order_status = READY_TO_SHIP, và tracking_no =  khác rỗng
    ...    3. ĐANG GIAO:  "SHIPPED" hoặc "TO_CONFIRM_RECEIVE"
    ...    4. ĐÃ GIAO : order_status: = "COMPLETED", và
    ...    LogisticsStatus = "LOGISTICS_DELIVERY_DONE"
    ...    5. YÊU CẦU HỦY: order_status: = "IN_CANCEL"

    [Arguments]    ${get_ma_dh_shopee}    ${order_Status}
    ${headers}    Create Dictionary    Content-Type=application/json
    ${data_update_stt}    Set Variable    { "orderSn": "${get_ma_dh_shopee}", "orderStatus": "${order_Status}", "tracking_no":"123" }
    Log    ${data_update_stt}
    Create Session    lolo1    ${endpoint_shopee_tool}   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_shopee_update_order_status}   data=${data_update_stt}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200

Tạo thông tin giao hàng shopee logistics
    [Arguments]     ${order_sn}      ${logisticsStatus}      #${shop_id}=2962
    ${headers}    Create Dictionary    Content-Type=application/json
    ${data}    Set Variable    { "trackingNumber": "5544", "logisticsStatus": "${logisticsStatus}", "shopId": ${shopee_api_shop_id}, "orderSn": "${order_sn}", "trackingInfo": [ { "ctime": 1638260454, "status": "DELIVERED", "description": "sandbox" }, { "ctime": 1638260392, "status": "PICKED_UP", "description": "sandbox (J&T Express:811000669344)" } ] }
    Log     ${data}
    Create Session    lolo1    ${endpoint_shopee_tool}   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_shopee_create_logistics}   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    201

Lấy chi tiết thông tin trạng thái đơn hàng
    [Documentation]   Lấy thông tin trạng thái đơn hàng và created at
    [Arguments]         ${order_sn}     ${shop_id}=${shopee_api_shop_id}
    ${headers}      create dictionary    Content-Type=application/json
    ${data}     set variable    {"shopid":"${shop_id}","ordersn_list":["${order_sn}"]}
    log    ${data}
    create session    lolo1     ${endpoint_shopee_tool}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=   post request    lolo1   ${endpoint_get_order}   data=${data}    headers=${headers}
    log    ${resp1.request.body}
    log    ${resp1.json()}
    log    ${resp1.status_code}
    should be equal as strings    ${resp1.status_code}      200
    ${get_order_status}     Get data from response json     ${resp1.json()}      $..order_status
    set test variable    ${get_order_status}    ${get_order_status}
    ${get_created_at}       Get data from response json     ${resp1.json()}      $..created_at
    set test variable    ${get_created_at}      ${get_created_at}
    ${get_shipping_carrier}     Get data from response json     ${resp1.json()}      $..shipping_carrier
    set test variable    ${get_shipping_carrier}    ${get_shipping_carrier}
    ${get_tracking_no}     Get data from response json     ${resp1.json()}      $..tracking_no
    set test variable    ${get_tracking_no}    ${get_tracking_no}
    ${get_item_name}      Get data from response json     ${resp1.json()}      $..item_name
    set test variable    ${get_item_name}       ${get_item_name}
    ${get_total_amount}     Get data from response json     ${resp1.json()}      $..total_amount
    set test variable    ${get_total_amount}      ${get_total_amount}
    [Return]    ${resp1}

Post Webhook trạng thái đơn
    [Documentation]     1. CHƯA XỬ LÝ: order_status = READY_TO_SHIP  tracking_no =rỗng
    ...    2. ĐÃ XỬ LÝ : order_status = READY_TO_SHIP, và tracking_no =  khác rỗng
    ...    3. ĐANG GIAO:  "SHIPPED" hoặc "TO_CONFIRM_RECEIVE"
    ...    4. ĐÃ GIAO : order_status: = "COMPLETED", và
    ...    LogisticsStatus = "LOGISTICS_DELIVERY_DONE"
    ...    5. YÊU CẦU HỦY: order_status: = "IN_CANCEL"

    [Arguments]    ${input_shopee}     ${order_sn}     ${order_Status}
    ${headers}    Create Dictionary    Content-Type=application/json
    ${timestamp}=    get timestamp
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data_webhook_update_stt}    Set Variable    { "shop_id": ${get_identitykey_id}, "code": 3, "data": { "ordersn": "${order_sn}", "status": "${order_Status}", "update_time" : ${timestamp} }, "timestamp": ${timestamp} }
    Log    ${data_webhook_update_stt}
    Create Session    lolo1    ${endpoint_shopee_webhook_tool}   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_shopee_webhook_update_stt}   data=${data_webhook_update_stt}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200

Get item name of shopee sandbox by SKU product
    [Arguments]     ${shopee_name}    ${ItemSku}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${shopee_name}
    ${get_shopee_channel_id}    catenate    ${get_shopee_channel_id}
    ${BRANCH_ID}                catenate    ${BRANCH_ID}
    ${endpoint_product_shopee}      replace string        ${endpoint_product_shopee}   {0}   ${get_shopee_channel_id}
    ${endpoint_product_shopee}      replace string        ${endpoint_product_shopee}   {1}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_shopee}     URL=${CHANNEL_API}
    ${get_name}      Get data from response json    ${get_resp}    $..Data[?(@.ItemSku=='${ItemSku}')].ItemName
    [Return]    ${get_name}

Get thông tin đơn hàng trên KV Pos
    [Arguments]     ${ordersn}     ${input_shopee}=${shopee_shop}    # ex: ordersn= KOL1644312720297
    ${headers}    Create Dictionary    Content-Type=application/json
    ${timestamp}=    get timestamp
     ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data_get_oders}    Set Variable    { "page": 1, "limit": 20, "search": "${ordersn}", "CreatedAtStart": ${timestamp}, "CreatedAtEnd": ${timestamp}, "BranchId": "${get_identitykey_id}", "tab": "unprocessed", "exact": true }
    Log    ${data_get_oders}
    Create Session    lolo1    ${endpoint_kvpos_oders}   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_get_oders}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1.json()}

Tạo đơn hàng có trạng thái UNPAID trên sàn Shopee Pos Online
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    ${tracking_No}=${EMPTY}
    #Chuyển bị data 'thông tin người dùng'
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${ten_kh}       catenate    AUTO_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    # Tạo đơn đặt hàng mới
    ${length}     Get Length    ${list_sku_san_pham}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
        ${get_item_id}   ${get_parent_item_id}     ${get_item_sku}    Get item id, parent item id and item sku in Shopee by Shopee Product Sku thr API    ${input_shopee}    ${list_sku_san_pham[${index}]}
        ${item_name}    Get item name of shopee sandbox by SKU product    ${input_shopee}    ${get_item_sku}
        IF     '${get_item_id}'=='${get_parent_item_id}'
            Append To List     ${data_item}     { "itemId": ${get_item_id}, "itemSku": "${get_item_sku}", "itemName": "${item_name}", "variationOriginalPrice": ${list_gia_san_pham[${index}]}, "variationQuantityPurchased": ${list_so_luong_san_pham[${index}]} }
        ELSE
            Append To List     ${data_item}     {"itemId":${get_parent_item_id},"itemSku":"${get_item_sku}", "itemName": "${item_name}","variationId":${get_item_id}, "variationSku":"${get_item_sku}","variationOriginalPrice": ${list_gia_san_pham[${index}]},"variationQuantityPurchased": ${list_so_luong_san_pham[${index}]}}
        END
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}         Catenate    { "recipientAddress": { "name": "${ten_kh}", "phone": "${dien_thoai}", "city": "${dia_chi}", "district": "${phuong_xa}", "state": "${dia_chi}", "fullAddress": "${dia_chi}" }, "messageToSeller": "${phuong_xa}", "note": "${phuong_xa}", "orderItems": [${data_item}], "trackingNo": "${trackingNo}", "buyerUsername": "${ten_kh}", "shopId": ${get_identitykey_id} }
    Log    ${data}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${endpoint_shopee_tool}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_shopee_create_order}   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    201
    #lấy ra orderSn
    ${get_ma_dh_shopee}      Get data from response json     ${resp.json()}      $..orderSn
    ${info}    create dictionary
    ...    ten_kh=${ten_kh}
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_shopee=${get_ma_dh_shopee}
    ...    item_id=${get_item_id}
    log to console    Đơn hàng có OrderSN '${get_ma_dh_shopee}' đã được tạo thành công
    [Return]    ${info}
    ${order_sn}     get from dictionary    ${info}      ma_dh_shopee
    set test variable    ${order_sn}        ${order_sn}

Lấy tất cả đơn hàng chưa sẵn sàng giao trong DS Đã xử lý
    Get BearerToken as suite variable    admin
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_cancel_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034,1106,1107,1108,1109,1110,1098,1099,1100,1101,1102,1103,1104,1105,78,1097,11,1096,9","tab":"processed","exact":true,"OrderProcess":1}
    Log    ${data_cancel_oder}
    Create Session    lolo1    ${endpoint_kvpos_oders}   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${get_oder_sn}     Get Value From Json    ${resp1.json()}    $..OrderId
    log    ${get_oder_sn}
    [Return]     ${get_oder_sn}

Đăng bán sản phẩm lên sàn Shopee với hàng không có phân loại
    [Arguments]     ${item_sku}     ${item_name}    ${description}    ${category_id}=101674   ${gia}=100000    ${ton}=1000    ${weight}=0.1    ${height}=10    ${length}=10   ${width}=10
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    ${data_create_oders}    Set Variable    {"kvProductId":0,"kvCategoryId":${category_id},"itemSku":"${item_sku}","itemName":"${item_name}","description":"${description}","hasVariants":false,"weight":${weight},"originalPrice":${gia},"promotionPrice":0,"kvStock":${ton},"dimension":{"packageHeight":${height},"packageLength":${length},"packageWidth":${width}},"type":"COMPLETED","channelProducts":[{"Name":"${shopee_shop}","sizeChart":"","channelId":${channel_id},"channelType":2,"shopId":"${shopee_api_shop_id}","status":"STATUS","image":{"imageIdList":["sg-11134201-22120-7o2v3da72ukv83"],"imageUrlList":["https://cf.shopee.vn/file/sg-11134201-22120-7o2v3da72ukv83"]},"tierVariation":[],"categoryId":101674,"brand":{"brandId":0,"originBrandName":"NoBrand"},"attributes":[],"logistics":[{"enabled":true,"codEnabled":true,"logisticId":5001,"logisticName":"Nhanh","channelId":"${shopee_api_shop_id}","channelName":"${shopee_shop}"},{"enabled":true,"codEnabled":true,"logisticId":5002,"logisticName":"Tiết kiệm","channelId":"${shopee_api_shop_id}","channelName":"${shopee_shop}"},{"enabled":true,"codEnabled":false,"logisticId":5000,"logisticName":"Hỏa Tốc","channelId":"${shopee_api_shop_id}","channelName":"${shopee_shop}"}]}]}
    Log    ${data_create_oders}
    Create Session    lolo1    ${endpoint_kvpos_oders}   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /omni/product-posts   data=${data_create_oders}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    Log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}

Đăng bán sản phẩm lên sàn Shopee với hàng phân loại
    [Arguments]     ${item_sku}     ${item_name}    ${description}   ${list_option}   ${list_gia}    ${list_ton}     ${category_id}=101674     ${weight}=0.1    ${height}=10    ${length}=10   ${width}=10
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    ${count}            get length      ${list_gia}
    ${variant_model}    set variable    ${EMPTY}
    FOR    ${index}     IN RANGE     ${count}
        ${variant_model}    catenate    ${variant_model}{"tierIndex":[${index}],"promotionPrice":0,"originalPrice":${list_gia}[${index}],"normalStock":${list_ton}[${index}],"modelSku":"${item_sku}-${index}"},
    END
    ${variant_model}    Get Substring   ${variant_model}    0    -1
    ${option_list}      set variable    ${EMPTY}
    FOR    ${item}      IN           @{list_option}
        ${option_list}      catenate    ${option_list}{"image":{"imageId":"","imageUrl":""},"option":"${item}"},
    END
    ${option_list}      Get Substring   ${option_list}      0    -1

    ${data_create_oders}     set variable    {"channelProducts":[{"attributes":[],"brand":{"brandId":0,"originBrandName":"NoBrand"},"categoryId":${category_id},"channelId":${channel_id},"channelType":2,"image":{"imageIdList":["sg-11134201-22120-u25n85x2kzkv69"],"imageUrlList":["https://cf.shopee.vn/file/sg-11134201-22120-u25n85x2kzkv69"]},"logistics":[{"channelId":"${shopee_api_shop_id}","channelName":"${shopee_shop}","codEnabled":false,"enabled":true,"logisticId":5000,"logisticName":"Hỏa Tốc"},{"channelId":"${shopee_api_shop_id}","channelName":"${shopee_shop}","codEnabled":true,"enabled":true,"logisticId":5001,"logisticName":"Nhanh"},{"channelId":"${shopee_api_shop_id}","channelName":"${shopee_shop}","codEnabled":true,"enabled":true,"logisticId":5002,"logisticName":"Tiết kiệm"}],"Name":"${shopee_shop}","shopId":"${shopee_api_shop_id}","sizeChart":"","status":"STATUS","tierVariation":[{"name":"Đơn vị tính","optionList":[${option_list}]}]}],"description":"${description}","dimension":{"packageHeight":${height},"packageLength":${length},"packageWidth":${width}},"hasVariants":true,"itemName":"${item_name}","itemSku":"","kvCategoryId":${category_id},"kvProductId":0,"kvStock":0,"originalPrice":0,"promotionPrice":0,"type":"COMPLETED","variantModel":[${variant_model}],"weight":${weight}}
    Log    ${data_create_oders}
    Create Session    lolo1    ${endpoint_kvpos_oders}   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /omni/product-posts   data=${data_create_oders}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    Log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}