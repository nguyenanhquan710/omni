*** Settings ***
Resource          ../api_access.robot
Resource          ../api_shopee.robot
Resource          api_pos.robot
Resource          ../api_tiktok.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py

*** Variables ***

*** Keywords ***
Click từ chối yêu cầu đổi trả cho đơn tiktok
    [Documentation]     reverse_reject_request_reason_1 : Lý do trả hàng của người mua không hợp lệ     reverse_reject_request_reason_3: Đã sử dụng hoặc bị hỏng
    ...     reverse_reject_request_reason_2 : Không áp dụng trả hàng do thay đổi ý định                 reverse_reject_request_reason_4: sản phẩm được giao đúng tiến độ
    [Arguments]    ${order_id}     ${return_id}    ${reject_reason_key}=reverse_reject_request_reason_1
    ${body}    set variable     {"ShopId":"${tiktok_api_shop_id}","OrderId":"${order_id}","ReturnId":"${return_id}","RejectReasonKey":"${reject_reason_key}","RejectComments":"AUTO TEST KOL - 14468"}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /returns/tiktok/reject      headers=${headers}    data=${body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    should contain      ${resp1.text}    "message":"OK"

Clik đồng ý Chỉ hoàn tiền đơn Tiktok
    [Arguments]     ${order_id}     ${return_id}
    ${body}    set variable     {"ShopId":"${tiktok_api_shop_id}","OrderId":"${order_id}","ReturnId":"${return_id}"}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /returns/tiktok/confirmed      headers=${headers}    data=${body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    should contain      ${resp1.text}    "message":"OK"

Click hủy đơn đặt hàng tiktok trên tab chưa xử lý
    [Documentation]     seller_cancel_reason_out_of_stock    = Hết hàng      seller_cancel_reason_wrong_price     = Lỗi định giá
    ...     seller_cancel_paid_reason_buyer_requested_cancellation    = Người mua yêu cầu hủy
    ...     seller_cancel_paid_reason_address_not_deliver     = Không thể giao hàng đến địa chỉ người mua
    [Arguments]       ${shop_name}     ${shop_id}    ${order_id}    ${cancel_reason}    #    ${san_tmdt}= shopee, tiki, tiktok...
    ${body}    set variable     {"ShopId":"${shop_id}","ShopName":"${shop_name}","OrderId":"${order_id}","Reason":"${cancel_reason}"}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /tiktok/orders/cancel      headers=${headers}    data=${body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    should contain      ${resp1.text}    "message":"OK"

In phiếu giao cho đơn hàng Tiktok
    [Documentation]     iN PHIẾU Giao 1 đơn hàng in phiếu giao phải in với đơn có Tracking no (dưới thông tin vận chuyển có Tracking no) => ko thì sẽ báo lỗi 412
    [Arguments]     ${ma_don_hang}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    /orders/airway-bills-v2?orderIds=${ma_don_hang}&platform=ShopeeOrder&airwayBillType=THERMAL_AIR_WAYBILL      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200

Click sẵn sàng giao với một đơn Tiktok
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

Xác nhận đơn hàng tiktok chưa xử lý trên posonline
    [Arguments]    ${order_id}      ${shop_id}=${tiktok_api_shop_id}    ${confirm}=true
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data}       catenate          {"orders":[{"ShopId":"${tiktok_api_shop_id}","ShopName":"${tiktok_shop}","OrderId":"${order_id}","Items":[{"PackageId":"1663315443492","PickUpType":1}]}]}
    Create Session    api    ${endpoint_kvpos_oders}  verify=True    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Post Request    api    /tiktok/orders/rts   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Lấy thông tin cấu hình thiết lập tính năng tiktok posonline
    ${headers}   create dictionary
    ...     Authorization=${bearertoken}
    ...     branchid=${BRANCH_ID}
    ...     retailer=${RETAILER_NAME}
    ...     accept=application/json
    create session    API   ${CHANNEL_API}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=    get request     API     /tiktok/${channel_id}    headers=${headers}
    log     ${response.text}
    set test variable    ${response}    ${response}
    [Return]     ${response}

Bật/Tắt đồng bộ đơn hàng tiktok posonline
    [Documentation]    Note:    sync_order_formula:         0=Hôm nay    -1=Sau khi thiết lập    7=7 ngày qua
    ...                         sync_order_formula_type:    1=Tạo   2=Tạo hoặc cập nhật
    [Arguments]    ${san_tmdt}      ${is_sync_onhand}=${True}    ${is_sync_order}=${True}    ${is_sync_price}=${True}
    ${json}=                evaluate        json.loads('''${response.text}''')    json
    ${new_json}    create dictionary
    ...     TiktokApp=${json}
    ...     IsSyncPrice=${is_sync_price}
    ...     IsSyncOnHand=${is_sync_onhand}
    ...     IsSyncOrder=${is_sync_order}
    ...     AuthId=${${san_tmdt}_auth_id_pos}
    ${headers}   create dictionary
    ...     Authorization=${bearertoken}
    ...     branchid=${BRANCH_ID}
    ...     retailer=${RETAILER_NAME}
    ...     Content-Type=application/json
    ${new_json}=      evaluate        json.dumps(${new_json})                 json
    ${new_json}     replace string    ${new_json}   "${${san_tmdt}_auth_id_pos}"    ${${san_tmdt}_auth_id_pos}
    log     ${new_json}
    create session    API   ${CHANNEL_API}  verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=    post request     API     /tiktok   data=${new_json}  headers=${headers}
    log     ${response}

API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok Pos
    [Documentation]    ADD mapping hàng hóa tại danh sách hàng liên kết
    [Arguments]         ${input_tiktok}     ${ma_Sku_sp_san}     ${ma_hh_KV}     ${ItemId_1}=no
    ${get_item_id}     ${get_map_id}     Get map id, item id in Tiktok by product code thr API     ${input_tiktok}    ${ma_Sku_sp_san}
    ${get_channel_id}   Get tiktok channel id thr API                     ${input_tiktok}
    ${response}         API GET thông tin hàng hóa trên sàn tiktok        ${input_tiktok}     ${ma_Sku_sp_san}
    ${ten_sp_tren_san}    get value from json      ${response.json()}    $..Data[?(@.ItemSku=='${ma_Sku_sp_san}')].ItemName
    ${ItemId}       get value from json            ${response.json()}    $..Data[?(@.ItemSku=='${ma_Sku_sp_san}')].ItemId
    ${ten_sp_tren_san}    set variable             ${ten_sp_tren_san}[0]
    ${ItemId_2}      set variable if     ${ItemId}    ${ItemId}[0]     0
    run keyword if       '${ItemId_2}'=='0'    Fail    Hàng hóa trên sàn có '${ma_Sku_sp_san}' không tồn tại
    ${ItemId}     set variable if     '${ItemId_1}'!='no'    ${ItemId_1}    ${ItemId_2}
    ${ParentItemId}       get value from json      ${response.json()}    $..Data[?(@.ItemId=='${ItemId}')].ParentItemId
    ${ParentItemId}       set variable             ${ParentItemId}[0]
    ${retailerID}   get retailerid
    ${kv_pr_id}     get product id     ${ma_hh_KV}
    ${ten_hh_kv}    ${none}    get product name and price frm api     ${ma_hh_KV}
    ${body}    catenate    {"ChannelProduct":{"BasePrice":0,"Price":0,"OnHand":0,"OnOrder":0,"Reserved":0,"EditChannelUrl":"https://seller-vn.tiktok.com/product/edit/${ParentItemId}","Id":"${get_map_id}","ItemId":"${ItemId}","ItemName":"${ten_sp_tren_san}","ItemSku":"${ma_Sku_sp_san}","ParentItemId":"${ParentItemId}","ChannelType":2,"Type":1,"RetailerId":${retailerID},"RetailerCode":"${RETAILER_NAME}","BranchId":${branch_id},"ChannelId":${get_channel_id},"IsConnected":false,"KvProductId":${kv_pr_id},"KvProductSku":"${ma_hh_KV}","ErrorMessage":"","Status":"UNLIST","isSearch":true,"productSearchParam":"${ma_hh_KV}","KvProductFullName":"${ten_hh_kv}"}}
    log        ${body}
    ${headers}   create dictionary    Retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     branchid=${BRANCH_ID}    accept=application/json
    create session    session1    ${CHANNEL_API}    headers=${headers}
    ${response}        post request      session1     /omnichannel/addproductandmapping    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Xóa mapping hàng hóa trên sàn tiktok Pos
    [Documentation]     CHÚ Ý SAU kyeword này sẽ tắt tự động mapping hh, vì không tắt mapping hh không xóa được mapping hh nếu trừng SKU
    ...    để xóa mapping 1-n nên truyền item id của sp thêm vào arguments vì đối với sp trùng sku trên sàn rất khó để xóa đúng sp cần xóa liên kết
    [Arguments]     ${input_tiktok}     ${ma_Sku_sp_san}    ${item_id}=no    ${auto_mapping_pr}=no
    run keyword if      '${auto_mapping_pr}'=='no'    Lấy thông tin cấu hình thiết lập                                tiktok
    run keyword if      '${auto_mapping_pr}'=='no'    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok              auto_mapping_product=${False}
    ${get_channel_id}   Get tiktok channel id thr API                     ${input_tiktok}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok             ${input_tiktok}      ${ma_Sku_sp_san}    #thay bằng tên HH nếu mapping trùng sku 1- n
    ${get_product_kv_id}    get value from json     ${resp.json()}    $.Data..KvProductId
    ${get_item_id_1}    get value from json     ${resp.json()}    $.Data..ItemId
    ${get_item_id}    set variable if     '${item_id}'!='no'     ${item_id}     ${get_item_id_1}[0]
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_product_kv_id}[0],"ChannelProductId":"${get_item_id}"}
    Log    ${data_str}
    ${headers}=    Create Dictionary    branchid=${BRANCH_ID}       retailer=${RETAILER_NAME}     Authorization=${bearertoken}    Content-Type=application/json;    accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}     timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo     /omnichannel/deleteProductMapping   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    run keyword if      '${auto_mapping_pr}'=='no'    Should Be Equal As Strings    ${resp.status_code}    200
    ${resp_2}    API GET thông tin hàng hóa trên sàn tiktok             ${input_tiktok}      ${ma_Sku_sp_san}
    run keyword if     '${auto_mapping_pr}'=='no'     should contain     ${resp_2.text}    KvProductSku":""
    return from keyword      ${resp}

Lấy danh sách đã liên kết hàng hóa Tiktok
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}  accept=application/json
    ${path}     set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=5&%24top=10&%24skip=0&IsConnected=true
    Create Session    API      ${CHANNEL_API}     headers=${headers}    verify=True
    ${response}=      get Request    API    ${path}
    log         ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Lấy danh sách chưa liên kết hàng hóa Tiktok
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}  accept=application/json
    ${path}     set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=5&%24top=10&%24skip=0&IsConnected=false
    Create Session    API      ${CHANNEL_API}     headers=${headers}    verify=True
    ${response}=      get Request    API    ${path}
    log         ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Tạo nhà cung cấp mới
    [Arguments]    ${ten_nha_cc}    ${ma_ncc}=auto    ${sdt_ncc}=auto
    ######### thông tin ncc
    ${retailer_id}      get retailerid
    ${ma_ncc_1}         generate random string      6           [LETTERS][NUMBERS]
    ${sdt_ncc_1}        generate random string      8           [NUMBERS]
    ${ma_ncc}           set variable if             '${ma_ncc}'=='auto'         ${ma_ncc_1}     ${ma_ncc}
    ${sdt_ncc}          set variable if             '${sdt_ncc}'=='auto'        ${sdt_ncc_1}    ${sdt_ncc}
    ######    post
    ${headers}          create dictionary   Authorization=${bearertoken}     branchid=${BRANCH_ID}     retailer=${RETAILER_NAME}    content-type=application/json; charset=utf-8
    create session      API             ${API_URL}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${body}             catenate            {"Supplier":{"BranchId":${BRANCH_ID},"Debt":0,"Type":0,"temploc":"","tempw":"","Code":"${ma_ncc}","Name":"${ten_nha_cc}","Phone":"09${sdt_ncc}","RetailerId":${retailer_id},"LocationName":"","WardName":"","SupplierGroupDetails":[]}}
    LOG    ${body}
    ${response}=        Post request        API     /suppliers    headers=${headers}     data=${body}
    log     ${response.text}
    log     ${response}
    should contain      ${response.text}    Thông tin nhà cung cấp được cập nhật thành công

Đăng bán sản phẩm lên sàn Tiktok với hàng không có phân loại
    [Arguments]     ${item_sku}     ${item_name}    ${description}    ${category_id}=601609   ${gia}=100000    ${ton}=1000    ${weight}=0.1    ${height}=10    ${length}=10   ${width}=10
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    ${data_create_oders}    Set Variable    {"kvProductId":0,"kvCategoryId":0,"itemSku":"${item_sku}","itemName":"${item_name}","description":"${description}","hasVariants":false,"weight":${weight},"originalPrice":${gia},"promotionPrice":0,"kvStock":${ton},"dimension":{"packageHeight":${height},"packageLength":${length},"packageWidth":${width}},"type":"COMPLETED","channelProducts":[{"Name":"${tiktok_shop}","sizeChart":"","channelId":${channel_id},"channelType":5,"shopId":"${tiktok_api_shop_id}","status":"STATUS","image":{"imageIdList":["tos-maliva-i-o3syd03w52-us/5023938ea15a498ab0633439ff4787e7"],"imageUrlList":["https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/5023938ea15a498ab0633439ff4787e7~tplv-o3syd03w52-origin-jpeg.jpeg?"]},"tierVariation":[],"categoryId":${category_id},"brand":{"brandId":0,"originBrandName":"NoBrand"},"attributes":[],"isCodOpen":true}]}
    Log    ${data_create_oders}
    Create Session    lolo1    ${endpoint_kvpos_oders}   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /omni/product-posts   data=${data_create_oders}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    Log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}

Đăng bán sản phẩm lên sàn Tiktok với hàng phân loại
    [Arguments]     ${item_sku}     ${item_name}    ${description}   ${list_option}   ${list_gia}    ${list_ton}     ${category_id}=601609     ${weight}=0.1    ${height}=10    ${length}=10   ${width}=10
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

    ${data_create_oders}     set variable    {"kvProductId":0,"kvCategoryId":0,"itemSku":"","itemName":"${item_name}","description":"${description}","hasVariants":true,"weight":${weight},"originalPrice":0,"promotionPrice":0,"kvStock":0,"dimension":{"packageHeight":${height},"packageLength":${length},"packageWidth":${width}},"type":"COMPLETED","variantModel":[${variant_model}],"channelProducts":[{"Name":"${tiktok_shop}","sizeChart":"","channelId":${channel_id},"channelType":5,"shopId":"${tiktok_api_shop_id}","status":"STATUS","image":{"imageIdList":["tos-maliva-i-o3syd03w52-us/a8aefaf8cb804a1b81495da379ca93db"],"imageUrlList":["https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/a8aefaf8cb804a1b81495da379ca93db~tplv-o3syd03w52-origin-jpeg.jpeg?"]},"tierVariation":[{"name":"Đơnvịtính","optionList":[${option_list}]}],"categoryId":${category_id},"brand":{"brandId":0,"originBrandName":"NoBrand"},"attributes":[],"isCodOpen":true}]}
    Log    ${data_create_oders}
    Create Session    lolo1    ${endpoint_kvpos_oders}   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /omni/product-posts   data=${data_create_oders}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    Log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}