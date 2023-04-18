*** Settings ***
Resource          api_access.robot
Resource          api_danhmuc_hanghoa.robot
Library           DateTime
Library           StringFormat
Library           ../Common/Lib/authorize.py
Resource          ../Api/api_thietlap.robot
Resource          Pos_Online/api_shopee.robot

*** Variables ***
#${endpoint_shopee_tool}                     https://kvpos.com:57723
${endpoint_shopee}                          /shopees
${endpoint_product_shopee}                  /omnichannel/getproductbychannelid?ChannelId={0}&BranchId={1}&channelType=2
${endpoint_add_product_shopee}              /omnichannel/addproductandmapping?kvuniqueparam=2020
${endpoint_delete_mapping}                  /omnichannel/deleteProductMapping?kvuniqueparam=2020
${endpoint_mapping_shopee}                  /omnichannel/mappingproducts?kvuniqueparam=2020
${endpoint_shopee_create_order}             /api/v1/orders/create
${endpoint_shopee_my_income}                /api/v1/orders/my_income/create
${endpoint_shopee_update_order_status}      /api/v1/orders/update/status
${endpoint_shopee_create_logistics}         /api/v1/logistics/tracking/create
${endpoint_shopee_update_logistics}         /api/v1/logistics/update/status
${endpoint_shopee_fee}                      /api/v1/orders/income/create
${endpaoint_shopee_update_fee}              /api/v1/orders/income/update
${endpoint_delete_item}                     /api/v1/item/delete
${endpoint_create_item}                     /api/v1/item/add
${endpoint_update_item}                     /api/v1/item/update
${endpoint_shopee_webhook}                  /api/webhookshopee

*** Keywords ***
Cập nhật thông tin trợ giá shopee
    [Documentation]     thêm loại thu khác, TC thêm trợ giá shopee
    ...     Cần bật Thu khác khi bán hàng tại thiết lập của hàng để vào  quản lý thu khác. Note mã thu khác đang được tạo tự động đối với keyword này
    [Arguments]    ${ma_thu_khac}        ${gia_tri}     ${Discount_Type}=VND    ${is_Active}=true     #${gia_tri} = số tiền thu khác
    ${retailer_id}    get retailerid
    ${resp1}    Lấy thông tin tên loại thu khác shopee    ${ma_thu_khac}
    ${id_thu_khac}      set variable     ${resp1.json()['Data'][0]['Id']}
    ${ten_loai_thu_khac}     set variable     ${resp1.json()['Data'][0]['Name']}
    ${id_nguoi_dung}    get user id
    ${body}    set variable     {"Surcharge":{"__type":"KiotViet.Persistence.Surcharge, KiotViet.Persistence","IdOld":0,"Id":${id_thu_khac},"Code":"${ma_thu_khac}","Name":"${ten_loai_thu_khac}","ForAllBranch":true,"Value":${gia_tri},"isActive":${is_Active},"isAuto":true,"RetailerId":667198,"CreatedDate":"2022-01-18T16:42:03.5330000+07:00","CreatedBy":${id_nguoi_dung},"ModifiedDate":"2022-03-29T18:06:13.2700000+07:00","ModifiedBy":${id_nguoi_dung},"isReturnAuto":false,"SurchargeBranches":[],"InvoiceOrderSurcharges":[],"Status":"Đang thu","IdForExpandRow":${id_thu_khac},"selectedBranch":[],"DiscountType":"${Discount_Type}"}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8
    Create Session    API    ${API_URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    API   /surcharge  data=${body}    headers=${headers}
    log    ${resp1.status_code}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    should contain     ${resp1.text}     Thông tin đối tác giao hàng được cập nhật thành công
    Log     ${resp1.json()['Id']}
    Log     ${resp1.json()['Code']}
    [Return]    ${resp1.json()['Id']}     ${resp1.json()['Code']}

Thêm loại thu khác
    [Documentation]     thêm loại thu khác, TC thêm trợ giá shopee
    ...     Cần bật Thu khác khi bán hàng tại thiết lập của hàng để vào  quản lý thu khác. Note mã thu khác đang được tạo tự động đối với keyword này
    [Arguments]    ${ma_thu_khac}     ${ten_loai_thu_khac}    ${gia_tri}     ${Discount_Type}=VND    ${is_Active}=true     #${gia_tri} = số tiền thu khác
    ${retailer_id}    get retailerid
    ${body}    set variable     {"Surcharge":{"ForAllBranch":true,"isAuto":true,"isActive":${is_Active},"DiscountType":"${Discount_Type}","Code":"${ma_thu_khac}","Name":"${ten_loai_thu_khac}","Value":${gia_tri},"RetailerId":${retailer_id},"SurchargeBranches":[]}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8
    Create Session    API    ${API_URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    API   /surcharge  data=${body}    headers=${headers}
    log    ${resp1.status_code}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    should contain     ${resp1.text}     Thông tin đối tác giao hàng được cập nhật thành công
    Log     ${resp1.json()['Id']}
    Log     ${resp1.json()['Code']}
    [Return]    ${resp1.json()['Id']}     ${resp1.json()['Code']}

Lấy thông tin tên loại thu khác shopee
    [Arguments]    ${ma_thu_khac}    # chỉ tìm được bằng mã
    ${retailer_id}    get retailerid
    ${path_search}    set variable     /surcharge?format=json&ForManage=true&Includes=SurchargeBranches&%24inlinecount=allpages&BranchIds=%5B${BRANCH_ID}%5D&%24filter=substringof(%27${ma_thu_khac}%27%2CCode)
    log    ${path_search}
    ${headers}    Create Dictionary    Retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8
    Create Session    API    ${API_URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    API     ${path_search}     headers=${headers}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Log    ${resp1.request.body}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${check}    run keyword and return status     Log     ${resp1.json()['Data'][0]['Id']}
    run keyword if     '${check}'=='False'    fail    '${ma_thu_khac}' chưa được tạo
    [Return]     ${resp1}

Xoá bảng giá thu khác
    [Documentation]     NOTE: Chỉ xóa được khi chưa có hóa đơn nào được xử dụng với tên thu khác được tạo
    [Arguments]     ${ma_thu_khac}
    ${resp1}    Lấy thông tin tên loại thu khác shopee    ${ma_thu_khac}
    ${id_thu_khac}      set variable     ${resp1.json()['Data'][0]['Id']}
    ${path_delete}    set variable    /surcharge/${id_thu_khac}?CompareCode=${ma_thu_khac}
    log    ${path_delete}
    ${headers}    Create Dictionary    Retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8
    Create Session    API    ${API_URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Delete Request    API     ${path_delete}     headers=${headers}
    log    ${resp1.status_code}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    should contain     ${resp1.text}    Xóa dữ liệu thành công

Lấy thông tin tồn kho của sp trên sàn
    [Arguments]    ${item_sku}
    ${get_map_id}   ${get_item_id}   ${get_parent_item_id}     Get map id, item id, parent item id in Shopee by item sku thr API     ${shopee_shop}    ${item_sku}
    ${response}     Get item information via shopee api     ${get_item_id}
    ${ton_sp_san}     set variable    ${response.json()['response']['item_list'][0]['stock_info_v2']['summary_info']['total_available_stock']}
    [Return]     ${ton_sp_san}

Tạo sản phẩm trên sàn shopee Platform SANDBOX
    [Arguments]    ${input_ten_sp}    ${seller_item_sku}    ${gia_sp}    ${sl_ton_kho}    ${change_image}=no     ${mo_ta_sp}=no
    [Documentation]    NOTE: Để tên sản phẩm, mô tả sản phẩm bằng tiếng anh, hoặc tiếng việt KHÔNG DẤU; vì để tiếng Việt sẽ lỗi "get signature"
    ...    Chú ý: do category_id (mỗi nghành hàng sẽ có 1 category_id) đc fix cứng nên muốn đổi ghành hàng thì cần thay đổi category_id và validate riêng.
    ...    khá phức tạp nên muốn thay đổi ghành hàng và nhóm hàng cần thay đổi tất cả các thông số đi kèm và logistics
    ...
    ${image_ulr}    set variable if    '${change_image}'=='no'    https://interactive-examples.mdn.mozilla.net/media/cc0-images/grapefruit-slice-332-332.jpg     ${change_image}
    ${mo_ta_sp_text}     set variable if    '${mo_ta_sp}'=='no'     Day la san pham KiotViet test shopee tao san pham    ${mo_ta_sp}     #yêu cầu ${mo_ta_sp} > 100 kí tự
    ${timestamp}=    get timestamp
    ${partner_key}  Catenate    ${shopee_api_secret_key}
    ${data}        set variable   {"category_id":102010,"name":"${input_ten_sp}","item_sku": "${seller_item_sku}","description":"${mo_ta_sp_text}, ${mo_ta_sp_text}, ${mo_ta_sp_text}","price":${gia_sp}.0,"stock":${sl_ton_kho},"attributes":[{"attributes_id":0,"value":"FOREVER"}],"images":[{"url":"${image_ulr}"}],"logistics":[{"logistic_id":50010,"size_id":1222,"enabled":true},{"logistic_id":50018,"size_id":1222,"enabled":true}],"weight":2.0,"package_width":5,"package_height":6,"package_length":4,"shopid":${shopee_api_shop_id},"partner_id":${shopee_api_partner_id},"timestamp":${timestamp}}
    log    ${data}
    ${sign}=    get signature    ${shopee_api_endpoint}    ${endpoint_create_item}    ${data}   ${partner_key}
    ${headers}=    Create Dictionary    Authorization=${sign}   Content-Type=application/json
    Create Session    API    ${shopee_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    API   ${endpoint_create_item}   data=${data}    headers=${headers}
    log    ${resp1.status_code}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${check_msg}    convert to string    ${resp1.json()}
    should contain    ${check_msg}    Add item success
    log to console     Add item "${input_ten_sp}" success

Xoá sản phẩm trên sàn shopee Platform SANDBOX
    [Arguments]    ${shopee_shop_name}      ${item_sku}
    ${get_item_id}   ${get_parent_item_id}     ${get_item_sku}    Get item id, parent item id and item sku in Shopee by Shopee Product Sku thr API    ${shopee_shop_name}    ${item_sku}
    run keyword if    '${get_item_id}'=='0' or '${get_parent_item_id}'=='0'    Fail    Sản phẩm có ${item_sku} không tồn tại trên ${shopee_shop_name}
    ${item_id}    set variable if   '${get_item_id}'=='${get_parent_item_id}'     ${get_item_id}    ${get_parent_item_id}
    ${timestamp}=    get timestamp
    ${partner_key}  Catenate    ${shopee_api_secret_key}
    ${data}        set variable   {"item_id":${item_id},"shopid":${shopee_api_shop_id},"partner_id":${shopee_api_partner_id},"timestamp":${timestamp}}
    ${sign}=    get signature    ${shopee_api_endpoint}    ${endpoint_delete_item}    ${data}   ${partner_key}
    ${headers}=    Create Dictionary    Authorization=${sign}   Content-Type=application/json
    Create Session    API    ${shopee_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    API   ${endpoint_delete_item}   data=${data}    headers=${headers}
    log    ${resp1.status_code}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${check_msg}    convert to string    ${resp1.json()}
    should contain    ${check_msg}    Delete item success
    log to console    Delete item "${item_sku}" success

Update các loại phí trả đối tác giao hàng
    [Arguments]    ${orderSn}   ${final_shipping_fee}       ${commission_fee}           ${service_fee}          ${seller_transaction_fee}
                   ...          ${seller_coin_cash_back}    ${buyer_paid_shipping_fee}=0
    ${data_fee}    Set Variable    { "order_income":{ "final_shipping_fee":${final_shipping_fee}, "commission_fee":${commission_fee}, "service_fee":${service_fee}, "seller_transaction_fee":${seller_transaction_fee}, "buyer_paid_shipping_fee":${buyer_paid_shipping_fee}, "seller_coin_cash_back":${seller_coin_cash_back} }, "orderSn": "${orderSn}" }
    Log    ${data_fee}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo1    ${endpoint_shopee_tool}   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    ${endpaoint_shopee_update_fee}    data=${data_fee}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Tạo Logistics tracking cho đơn hàng shopee
    [Arguments]    ${orderSn}       ${logisticsStatus}=LOGISTICS_REQUEST_CREATED
    FOR    ${i}    IN RANGE     3
        #tẠO Logistics
        ${trackingNumber}    generate random string      6      [NUMBERS]
        ${data_logistics}    set variable      { "trackingNumber": "GHN${trackingNumber}", "logisticsStatus": "${logisticsStatus}", "shopId": ${shopee_api_shop_id}, "orderSn": "${orderSn}" }
        Log    ${data_logistics}
        ${headers}    Create Dictionary    Content-Type=application/json
        Create Session    ss1   ${endpoint_shopee_tool}   timeout=${timeout}     max_retries=${max_retries}
        ${resp}=    Post Request    ss1    /api/v1/logistics/tracking/create    data=${data_logistics}    headers=${headers}
        Log    ${resp.request.body}
        Log    ${resp.json()}
        log    ${resp.status_code}
        Should Be Equal As Strings    ${resp.status_code}    201
        # Kiểm tra logistics phải tạo thành công
        ${timestamp}=    get timestamp
        ${data_get_logistics}    set variable      { "ordersn": "${orderSn}", "shopid": ${shopee_api_shop_id}, "partner_id":${shopee_api_partner_id}, "timestamp": ${timestamp} }
        Log    ${data_get_logistics}
        ${headers}    Create Dictionary    Content-Type=application/json
        Create Session    ss1   ${endpoint_shopee_tool}   timeout=${timeout}     max_retries=${max_retries}
        ${resp}=    Post Request    ss1    /api/v1/logistics/tracking    data=${data_get_logistics}    headers=${headers}
        Log    ${resp.request.body}
        Log    ${resp.json()}
        log    ${resp.status_code}
        Should Be Equal As Strings    ${resp.status_code}    200
        ${check_pass_msg}    convert to string      ${resp.json()}
        log    ${check_pass_msg}
        ${check_pass}    run keyword and return status     should contain     ${check_pass_msg}     ${orderSn}
        exit for loop if    ${check_pass}
        sleep    2s
    END

Tạo các loại phí trả đối tác giao hàng
    [Arguments]    ${orderSn}   ${final_shipping_fee}=0       ${commission_fee}=0           ${service_fee}=0          ${seller_transaction_fee}=0
                   ...          ${seller_coin_cash_back}=0    ${buyer_paid_shipping_fee}=0
    ${data_fee}    Set Variable    { "order_income":{ "final_shipping_fee":${final_shipping_fee}, "commission_fee":${commission_fee}, "service_fee":${service_fee}, "seller_transaction_fee":${seller_transaction_fee}, "buyer_paid_shipping_fee":${buyer_paid_shipping_fee}, "seller_coin_cash_back":${seller_coin_cash_back} }, "orderSn": "${orderSn}" }
    Log    ${data_fee}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo1    ${endpoint_shopee_tool}   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    ${endpoint_shopee_fee}    data=${data_fee}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    201

Get item id, parent item id and item sku in Shopee by Shopee Product Sku thr API
    [Arguments]     ${input_shopee}    ${input_product}
    Log    ${input_product}
    ${get_resp}   API GET thông tin hàng hóa trên sàn Shopee     ${input_shopee}    ${input_product}
    ${get_item_id}      get value from json    ${get_resp.json()}    $..Data[?(@.ItemSku=='${input_product}')].ItemId
    ${get_item_id}    set variable if    ${get_item_id}      ${get_item_id}[0]     0
    run keyword if     '${get_item_id}'=='0'    FAIL      Kiểm tra lại SKU '${input_product}', sản phẩm này không tìm thấy Item ID
    ${get_parent_item_id}      get value from json     ${get_resp.json()}    $..Data[?(@.ItemSku=='${input_product}')].ParentItemId
    ${get_item_sku_id}      get value from json      ${get_resp.json()}    $..Data[?(@.ItemSku=='${input_product}')].ItemSku
    [Return]       ${get_item_id}    ${get_parent_item_id}[0]    ${get_item_sku_id}[0]

Tạo đơn đặt hàng shopee có các phí sàn thu
    [Documentation]    Công thức tính: Tổng các phí sàn thu
        ...    Trường hợp đơn hàng hoàn thành tổng phí sàn thu bằng tổng các phí
        ...    Phí dịch vụ: service_fee
        ...    Phí thanh toán: seller_transaction_fee
        ...    Phí cố định: commission_fee
        ...    Phí vận chuyển (Không tính trợ giá) = - (phí vận chuyển thực tế (final_shipping_fee) + phí vận chuyển ng mua trả (buyer_paid_shipping_fee ))
        ...    Trường hợp đơn hàng chuyển hoàn(Hủy do giao hàng thất bại) tổng phí sàn thu = 0
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}    ${list_so_luong_san_pham}    ${list_gia_san_pham}     ${tro_gia_shopee}=0    ${service_fee}=0    ${seller_transaction_fee}=0
    ...     ${commission_fee}=0     ${final_shipping_fee}=0    ${buyer_paid_shipping_fee}=0    ${giam_gia_dh}=0
    ######### Tạo đơn hàng mới ##########
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${ten_kh}       catenate    AUTO_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    ${length}     Get Length    ${list_sku_san_pham}
    ${data_item}      Create List
    ${data_item_Escrow}    create list
    FOR    ${index}      IN RANGE    ${length}
        ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${input_shopee}     ${list_sku_san_pham[${index}]}
        ${get_item_id}     set variable    ${resp.json()['Data'][0]['ItemId']}
        ${get_parent_item_id}     set variable    ${resp.json()['Data'][0]['ParentItemId']}
        ${get_item_sku}         set variable        ${resp.json()['Data'][0]['ItemSku']}
        ${get_item_name}    set variable                ${resp.json()['Data'][0]['ItemName']}
        ${tien_sp}    evaluate    ${list_so_luong_san_pham[${index}]}*${list_gia_san_pham[${index}]}
        ${tien_sp_discount}    evaluate    ${tien_sp}-${giam_gia_dh}
        IF     '${get_item_id}'=='${get_parent_item_id}'
            Append To List     ${data_item}     { "itemId": "${get_item_id}", "itemSku": "${get_item_sku}", "itemName": "${get_item_name}", "variationOriginalPrice": ${list_gia_san_pham[${index}]}, "variationQuantityPurchased": ${list_so_luong_san_pham[${index}]} }
            Append To List     ${data_item_Escrow}     { "item_id": ${get_item_id }, "item_name": "${get_item_name}", "item_sku": "${get_item_sku}", "model_id": 0, "model_name": "", "model_sku": "", "original_price": ${tien_sp}, "discounted_price": ${tien_sp_discount}, "discount_from_coin": 0, "discount_from_voucher_shopee": 0, "discount_from_voucher_seller": 0, "activity_type": "", "is_main_item": false, "activity_id": 0, "quantity_purchased": ${list_so_luong_san_pham}[${index}] }
        ELSE
            Append To List     ${data_item}     {"itemId":${get_parent_item_id},"itemSku":"${get_item_sku}","variationId":${get_item_id},"variationSku":"${get_item_sku}","variationOriginalPrice": ${list_gia_san_pham[${index}]},"variationQuantityPurchased": ${list_so_luong_san_pham[${index}]}}
            Append To List     ${data_item_Escrow}     { "item_id": ${get_parent_item_id }, "item_name": "${get_item_name}", "item_sku": "${get_item_sku}", "model_id": 0, "model_name": "", "model_sku": "", "original_price": ${tien_sp}, "discounted_price": ${tien_sp_discount}, "discount_from_coin": 0, "discount_from_voucher_shopee": 0, "discount_from_voucher_seller": 0, "activity_type": "", "is_main_item": false, "activity_id": 0, "quantity_purchased": ${list_so_luong_san_pham}[${index}] }
        END
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}         Catenate    { "recipientAddress": { "name": "${ten_kh}", "phone": "${dien_thoai}", "city": "${dia_chi}", "district": "${phuong_xa}", "state": "${phuong_xa}", "fullAddress": "${dia_chi}_${phuong_xa}" }, "messageToSeller": "gửi hàng phải đúng phân loại, k thì không nhận hàng", "note": "đơn đặt hàng Auto", "orderItems":[${data_item}], "trackingNo": "9000", "buyerUsername": "${ten_kh}", "shopId": "${get_identitykey_id}" }
    Log    ${data}
    ${headers}    Create Dictionary      Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    Create Session    lolo    ${endpoint_shopee_tool}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_shopee_create_order}   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    201
    ${get_ma_dh_shopee}      Get data from response json     ${resp.json()}      $..orderSn
    ####### Tạo Escrow detail
    ${data_item_Escrow}    Convert List to String     ${data_item_Escrow}
    ${data_escrow_detail}    Set Variable    { "order_sn": "${get_ma_dh_shopee} ", "shop_id": ${get_identitykey_id}, "buyer_user_name": "${ten_kh}", "return_order_sn_list": [], "order_income": { "escrow_amount": 0, "buyer_total_amount": 0, "original_price": 0, "seller_discount": 0, "shopee_discount": ${tro_gia_shopee}, "voucher_from_seller": 0, "voucher_from_shopee": 0, "coins": 0, "buyer_paid_shipping_fee": ${buyer_paid_shipping_fee}, "buyer_transaction_fee": 0, "cross_border_tax": 0, "payment_promotion": 0, "commission_fee": ${commission_fee}, "service_fee": ${service_fee}, "seller_transaction_fee": ${seller_transaction_fee}, "seller_lost_compensation": 0, "seller_coin_cash_back": 0, "escrow_tax": 0, "final_shipping_fee": ${final_shipping_fee}, "actual_shipping_fee": 0, "shopee_shipping_rebate": 0, "shipping_fee_discount_from_3pl": 0, "seller_shipping_discount": 0, "estimated_shipping_fee": 3.99, "seller_voucher_code": [], "drc_adjustable_refund": 0, "cost_of_goods_sold": 0, "original_cost_of_goods_sold": 3000, "original_shopee_discount": 0, "seller_return_refund": 2988.99, "reverse_shipping_fee": 0,"items": [${data_item_Escrow}] } }
    Log    ${data_escrow_detail}
    Create Session    lolo1    ${endpoint_shopee_tool}   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /api/v2/payment/escrow_detail   data=${data_escrow_detail}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    201
    ########## Tạo thông tin giao hàng
    ${info}    create dictionary
    ...    ten_kh=${ten_kh}
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_shopee=${get_ma_dh_shopee}
    ...    item_id=${get_item_id}
    [Return]    ${info}

Create order Shopee
    [Documentation]     Tạo đơn đặt hàng shopee luồng Omni channel. 1: Tạo đơn đặt hàng mới -> Tạo thông tin phí -> Tạo Escrow detail
            ...         -> Tạo thông tin giao hàng    -> Bắn webhook đơn
    [Arguments]    ${input_shopee}   ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}      ${giam_gia_dh}=0      ${tro_gia_shopee}=0
    ######### Tạo đơn hàng mới ##########
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${ten_kh}       catenate    AUTO_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    ${length}     Get Length    ${list_sku_san_pham}
    ${data_item}      Create List
    ${data_item_Escrow}    create list
    FOR    ${index}      IN RANGE    ${length}
        ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${input_shopee}     ${list_sku_san_pham[${index}]}
        ${get_item_id}     set variable    ${resp.json()['Data'][0]['ItemId']}
        ${get_parent_item_id}     set variable    ${resp.json()['Data'][0]['ParentItemId']}
        ${get_item_sku}         set variable        ${resp.json()['Data'][0]['ItemSku']}
        ${get_item_name}    set variable                ${resp.json()['Data'][0]['ItemName']}
        ${tien_sp}    evaluate    ${list_so_luong_san_pham[${index}]}*${list_gia_san_pham[${index}]}
        ${tien_sp_discount}    evaluate    ${tien_sp}-${giam_gia_dh}
        IF     '${get_item_id}'=='${get_parent_item_id}'
            Append To List     ${data_item}     { "itemId": "${get_item_id}", "itemSku": "${get_item_sku}", "itemName": "${get_item_name}", "variationOriginalPrice": ${list_gia_san_pham[${index}]}, "variationQuantityPurchased": ${list_so_luong_san_pham[${index}]} }
            Append To List     ${data_item_Escrow}     { "item_id": ${get_item_id }, "item_name": "${get_item_name}", "item_sku": "${get_item_sku}", "model_id": 0, "model_name": "", "model_sku": "", "original_price": ${tien_sp}, "discounted_price": ${tien_sp_discount}, "discount_from_coin": 0, "discount_from_voucher_shopee": 0, "discount_from_voucher_seller": 0, "activity_type": "", "is_main_item": false, "activity_id": 0, "quantity_purchased": ${list_so_luong_san_pham}[${index}] }
        ELSE
            Append To List     ${data_item}     {"itemId":${get_parent_item_id},"itemSku":"${get_item_sku}","variationId":${get_item_id},"variationSku":"${get_item_sku}","variationOriginalPrice": ${list_gia_san_pham[${index}]},"variationQuantityPurchased": ${list_so_luong_san_pham[${index}]}}
            Append To List     ${data_item_Escrow}     { "item_id": ${get_parent_item_id }, "item_name": "${get_item_name}", "item_sku": "${get_item_sku}", "model_id": 0, "model_name": "", "model_sku": "", "original_price": ${tien_sp}, "discounted_price": ${tien_sp_discount}, "discount_from_coin": 0, "discount_from_voucher_shopee": 0, "discount_from_voucher_seller": 0, "activity_type": "", "is_main_item": false, "activity_id": 0, "quantity_purchased": ${list_so_luong_san_pham}[${index}] }
        END
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}         Catenate    { "recipientAddress": { "name": "${ten_kh}", "phone": "${dien_thoai}", "city": "${dia_chi}", "district": "${phuong_xa}", "state": "${phuong_xa}", "fullAddress": "${dia_chi}_${phuong_xa}" }, "messageToSeller": "gửi hàng phải đúng phân loại, k thì không nhận hàng", "note": "đơn đặt hàng Auto", "orderItems":[${data_item}], "trackingNo": "9000", "buyerUsername": "${ten_kh}", "shopId": "${get_identitykey_id}" }
    Log    ${data}
    ${headers}    Create Dictionary      Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    Create Session    lolo    ${endpoint_shopee_tool}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_shopee_create_order}   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    201
    ${get_ma_dh_shopee}      Get data from response json     ${resp.json()}      $..orderSn
    ### Tạo thông tin phí
    ####### Tạo Escrow detail
    ${data_item_Escrow}    Convert List to String     ${data_item_Escrow}
    ${data_escrow_detail}    Set Variable    { "order_sn": "${get_ma_dh_shopee} ", "shop_id": ${get_identitykey_id}, "buyer_user_name": "${ten_kh}", "return_order_sn_list": [], "order_income": { "escrow_amount": 0, "buyer_total_amount": 0, "original_price": 0, "seller_discount": 0, "shopee_discount": ${tro_gia_shopee}, "voucher_from_seller": 0, "voucher_from_shopee": 0, "coins": 0, "buyer_paid_shipping_fee": 0, "buyer_transaction_fee": 0, "cross_border_tax": 0, "payment_promotion": 0, "commission_fee": 0, "service_fee": 0, "seller_transaction_fee": 0, "seller_lost_compensation": 0, "seller_coin_cash_back": 0, "escrow_tax": 0, "final_shipping_fee": 0, "actual_shipping_fee": 0, "shopee_shipping_rebate": 0, "shipping_fee_discount_from_3pl": 0, "seller_shipping_discount": 0, "estimated_shipping_fee": 3.99, "seller_voucher_code": [], "drc_adjustable_refund": 0, "cost_of_goods_sold": 0, "original_cost_of_goods_sold": 3000, "original_shopee_discount": 0, "seller_return_refund": 2988.99, "reverse_shipping_fee": 0,"items": [${data_item_Escrow}] } }
    Log    ${data_escrow_detail}
    Create Session    lolo1    ${endpoint_shopee_tool}   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /api/v2/payment/escrow_detail   data=${data_escrow_detail}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    201
    ########## Tạo thông tin giao hàng
    ${info}    create dictionary
    ...    ten_kh=${ten_kh}
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_shopee=${get_ma_dh_shopee}
    ...    item_id=${get_item_id}
    [Return]    ${info}

Tạo thông tin giao hàng
    [Documentation]     GHN324242 Là mã đối tác vận chuyển của shopee
    ...     Tài liệu về logistic https://citigo.atlassian.net/wiki/spaces/KOL/pages/42771415662/TMDT+Shopee+Lazada+x+kiotviet, https://open.shopee.com/documents/v1/Data%20Definition?module=63&type=2
    ...    Keyword này để mặc định logisticsStatus = LOGISTICS_NOT_START
    ...    Note cần thay thông tin logistic status để phù hợp với TC hóa đơn
    [Arguments]    ${input_shopee}     ${order_sn}    ${tracking_number}=GHN324242    ${logistics_status}=LOGISTICS_NOT_START     ${trackingInfo_status_1}=DELIVERED      ${trackingInfo_status_2}=PICKED_UP
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${timestamp}    get timestamp
    ${body}    set variable     { "trackingNumber": "${tracking_number}", "logisticsStatus": "${logistics_status}", "shopId": ${get_identitykey_id}, "orderSn": "${order_sn}", "trackingInfo": [ { "ctime": ${timestamp}, "status": "${trackingInfo_status_1}", "description": "sandbox" }, { "ctime": ${timestamp}, "status": "${trackingInfo_status_2}", "description": "sandbox (J&T Express:811000669344)" } ] }
    ${headers}    Create Dictionary    Content-Type=application/json    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    Create Session    ss1    ${endpoint_shopee_tool}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    ss1    /api/v1/logistics/tracking/create   data=${body}    headers=${headers}
    log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    201

Cập nhật trạng thái logistic
    [Arguments]     ${order_sn}    ${logistic_status}
    ${body}    set variable     { "orderSn": "${order_sn}", "logisticsStatus": "${logistic_status}" }
    ${headers}    Create Dictionary    Content-Type=application/json    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    Create Session    ss1     ${endpoint_shopee_tool}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    ss1    /api/v1/logistics/update/status   data=${body}    headers=${headers}
    Should Be Equal As Strings    ${resp.status_code}    200
    should be equal as strings      ${resp.text}     true

Call shopee webhook create order
    [Arguments]    ${ma_dh}    ${status}    ${shop_id}=${shopee_api_shop_id}   ${code}=3
    ${timestamp}    get timestamp
    ${body}    set variable     {"shop_id":${shopid},"code":${code},"data":{"ordersn":"${ma_dh}","status":"${status}","update_time":${timestamp}}}
    ${headers}    Create Dictionary    Content-Type=application/json    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    Create Session    webhook     ${endpoint_webhook_tool}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    webhook    /api/webhookshopee   data=${body}    headers=${headers}
    Should Be Equal As Strings    ${resp.status_code}    200

Get shopee channel id and identitykey id thr API
    [Arguments]     ${input_shopee}
    ${get_resp}     Get Request and return body    ${endpoint_shopee}   URL=${CHANNEL_API}
    ${jsonpath_identityke_id}    Catenate    $..Data[?(@.Name=='${input_shopee}')].IdentityKey    #${input_shopee}
    ${jsonpath_shopee_id}    Catenate    $..Data[?(@.Name=='${input_shopee}')].Id    #${input_shopee}
    ${get_identitykey_id}    Get data from response json     ${get_resp}   ${jsonpath_identityke_id}
    ${get_shopee_channel_id}    Get data from response json     ${get_resp}   ${jsonpath_shopee_id}
    Return From Keyword    ${get_shopee_channel_id}     ${get_identitykey_id}

Get map id, item id, parent item id in Shopee by item sku thr API
    [Arguments]     ${input_shopee}    ${input_ma_hh_shopee}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${endpoint_product_shopee}      StringFormat.Format String     ${endpoint_product_shopee}    ${get_shopee_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_shopee}     URL=${CHANNEL_API}
    ${jsonpath_item_id}     StringFormat.Format String     $..Data[?(@.ItemSku=='{0}')].ItemId    ${input_ma_hh_shopee}
    ${get_item_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemSku=='${input_ma_hh_shopee}')].ItemId
    ${get_map_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemSku=='${input_ma_hh_shopee}')].Id
    ${get_parent_item_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemSku=='${input_ma_hh_shopee}')].ParentItemId
    Return From Keyword       ${get_map_id}   ${get_item_id}    ${get_parent_item_id}

Get map id, item id, parent item id in Shopee by item id thr API
    [Arguments]     ${input_shopee}    ${item_id}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${endpoint_product_shopee}      StringFormat.Format String     ${endpoint_product_shopee}    ${get_shopee_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_shopee}     URL=${CHANNEL_API}
    ${jsonpath_item_id}     StringFormat.Format String     $..Data[?(@.ItemId=='{0}')].ItemId    ${item_id}
    ${get_item_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemId=='${item_id}')].ItemId
    ${get_map_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemId=='${item_id}')].Id
    ${get_parent_item_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemId=='${item_id}')].ParentItemId
    ${get_item_sku}      Get data from response json    ${get_resp}    $..Data[?(@.ItemId=='${item_id}')].ItemSku
    [Return]      ${get_map_id}   ${get_item_id}    ${get_parent_item_id}   ${get_item_sku}

Get kv product id, item id by shopee sku thr API
    [Arguments]     ${input_shopee}    ${shopee_sku_id}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${endpoint_product_shopee}      StringFormat.Format String     ${endpoint_product_shopee}    ${get_shopee_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_shopee}     URL=${CHANNEL_API}
    ${get_kv_product_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemSku=='${shopee_sku_id}')].KvProductId
    ${get_item_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemSku=='${shopee_sku_id}')].ItemId
    [Return]      ${get_kv_product_id}      ${get_item_id}

Get item id, parent item id and item sku in Shopee by Kv Product Sku thr API
    [Arguments]     ${input_shopee}    ${input_product}
    Log    ${input_product}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${endpoint_product_shopee}      StringFormat.Format String     ${endpoint_product_shopee}    ${get_shopee_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_shopee}     URL=${CHANNEL_API}
    ${get_item_id}      Get data from response json    ${get_resp}    $..Data[?(@.KvProductSku=='${input_product}')].ItemId
    ${get_parent_item_id}      Get data from response json    ${get_resp}    $..Data[?(@.KvProductSku=='${input_product}')].ParentItemId
    ${get_item_sku_id}      Get data from response json    ${get_resp}    $..Data[?(@.KvProductSku=='${input_product}')].ItemSku
    Return From Keyword        ${get_item_id}    ${get_parent_item_id}    ${get_item_sku_id}

Get item id in Shopee by product code thr API
    [Arguments]     ${input_shopee}    ${input_product}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${endpoint_product_shopee}      StringFormat.Format String     ${endpoint_product_shopee}    ${get_shopee_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_shopee}     URL=${CHANNEL_API}
    ${jsonpath_item_id}   Set Variable    $..Data[?(@.KvProductSku=='${input_product}')].ItemId
    ${get_item_id}      Get data from response json    ${get_resp}    ${jsonpath_item_id}
    Return From Keyword   ${get_item_id}

Get list item id by list product code in Shopee thr API
    [Arguments]     ${input_shopee}    ${list_product}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${endpoint_product_shopee}      StringFormat.Format String     ${endpoint_product_shopee}    ${get_shopee_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_shopee}     URL=${CHANNEL_API}
    ${list_item_id}     Create List
    FOR    ${item_pr}    IN ZIP    ${list_product}
         ${jsonpath_item_id}     StringFormat.Format String     $..Data[?(@.KvProductSku=='{0}')].ItemId    ${item_pr}
         ${get_item_id}      Get data from response json    ${get_resp}    ${jsonpath_item_id}
         Append To List      ${list_item_id}   ${get_item_id}
    END
    Log    ${list_item_id}
    Return From Keyword   ${list_item_id}

Mapping product with shopee thr API
    [Arguments]   ${input_shopee}    ${input_ma_hh_shopee}   ${input_product}
    ${get_map_id}  ${get_item_id}   ${get_parent_item_id}    Get map id, item id, parent item id in Shopee by item sku thr API     ${input_shopee}    ${input_ma_hh_shopee}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${get_product_id}   Get product id thr API    ${input_product}
    ${get_retailer_id}    Get RetailerID
    ${data_str}    Set Variable     {"ChannelProduct":{"BasePrice":0,"Price":0,"OnHand":0,"OnOrder":0,"Reserved":0,"EditChannelUrl":"https://banhang.test-stable.vn/portal/product/${get_item_id}","Id":"${get_map_id}","ItemId":${get_item_id},"ItemSku":"${input_ma_hh_shopee}","ParentItemId":${get_parent_item_id},"ChannelType":2,"Type":1,"RetailerId":${get_retailer_id},"RetailerCode":"${RETAILER_NAME}","BranchId":${BRANCH_ID},"ChannelId":${get_shopee_channel_id},"IsConnected":false,"CreatedDate":"","ModifiedDate":"","KvProductId":${get_product_id},"KvProductSku":"${input_product}","ErrorMessage":"","isSearch":true,"Status": "NORMAL","productSearchParam":"","KvProductFullName":"Dầu gội số 5"}}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;  accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_add_product_shopee}   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Delete product mapping Shopee thr API
    [Arguments]     ${input_shopee}     ${shopee_product_sku}
    Lấy thông tin cấu hình thiết lập                                shopee
    Tùy chỉnh đồng bộ mapping hàng hóa                              shopee              auto_mapping_product=${False}
    ${get_kv_product_id}          ${get_item_id}     Get kv product id, item id by shopee sku thr API     ${input_shopee}    ${shopee_product_sku}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API            ${input_shopee}
    ${data_str}    Set Variable     {"ChannelId":${get_shopee_channel_id},"KvProductId":${get_kv_product_id},"ChannelProductId":${get_item_id}}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;  branchid=${BRANCH_ID}     retailer=${RETAILER_NAME}     accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_delete_mapping}   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Delete product mapping Shopee if mapping is visible thr API
    [Arguments]     ${input_shopee}     ${shopee_product_sku}
    Delete product mapping Shopee thr API    ${input_shopee}     ${shopee_product_sku}

Update order status thr API
    [Arguments]     ${input_shopee}     ${input_ma_dh}    ${input_order_status}
    Log    update order
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data_str}    Set Variable    {"orderSn": "${input_ma_dh}", "orderStatus": "${input_order_status}"}
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${endpoint_shopee_tool}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_shopee_update_order_status}   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Update order status cancelled Shopee thr API
    [Arguments]     ${input_shopee}     ${input_ma_dh}    ${input_order_status}   #${logistics_status}
    Log    update order
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data_str}    Set Variable    {"orderSn": "${input_ma_dh}", "orderStatus": "${input_order_status}"}
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${endpoint_shopee_tool}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_shopee_update_order_status}   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    #
#    Log    create logistic
#    ${logistics_status}   Set Variable If    '${logistics_status}'=='none'    ${EMPTY}     ${logistics_status}
#    ${data_logistic}    Set Variable    {"trackingNumber": "GHN324242","logisticsStatus": "${logistics_status}","shopId": ${get_identitykey_id},"orderSn": "${input_ma_dh}"}
#    Log    ${data_logistic}
#    Create Session    lolo2    ${endpoint_shopee_tool}      verify=True   timeout=${timeout}     max_retries=${max_retries}
#    ${resp1}=    Post Request    lolo2    ${endpoint_shopee_create_logistics}   data=${data_logistic}    headers=${headers}
#    Log    ${resp1.request.body}
#    Log    ${resp1.json()}
#    log    ${resp1.status_code}
#    Should Be Equal As Strings    ${resp1.status_code}    201
#    Run Keyword If    '${logistics_status}'=='LOGISTICS_READY'   Should Be Equal As Strings    ${resp1.status_code}    201    ELSE    Should Be Equal As Strings    ${resp1.status_code}    400

Update order status Shopee thr API
    [Arguments]     ${input_shopee}     ${input_ma_dh}    ${input_order_status}   ${logistics_status}
    Log    update order
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data_str}    Set Variable    {"orderSn": "${input_ma_dh}", "orderStatus": "${input_order_status}"}
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${endpoint_shopee_tool}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_shopee_update_order_status}   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    #
#    Log    create logistic
#    ${logistics_status}   Set Variable If    '${logistics_status}'=='none'    ${EMPTY}     ${logistics_status}
#    ${trackingNumber}    generate random string      6      [NUMBERS]
#    ${data_logistic}    Set Variable    {"trackingNumber": "GHN${trackingNumber}","logisticsStatus": "${logistics_status}","shopId": ${get_identitykey_id},"orderSn": "${input_ma_dh}"}
#    Log    ${data_logistic}
#    Create Session    lolo2    ${endpoint_shopee_tool}      verify=True   timeout=${timeout}     max_retries=${max_retries}
#    ${resp1}=    Post Request    lolo2    ${endpoint_shopee_create_logistics}   data=${data_logistic}    headers=${headers}
#    Log    ${resp1.request.body}
#    Log    ${resp1.json()}
#    log    ${resp1.status_code}
##    Run Keyword If    '${logistics_status}'=='LOGISTICS_READY'   Should Be Equal As Strings    ${resp1.status_code}    201    ELSE    Should Be Equal As Strings    ${resp1.status_code}    400
#    Should Be Equal As Strings    ${resp1.status_code}    201
    Log    create my income
    ${data_my_income}    Set Variable    {"order":{"orderSn": "${input_ma_dh}","shopId": ${get_identitykey_id},"incomeDetails":{"voucherSeller": 1000}}}
    Log    ${data_my_income}
    Create Session    lolo2    ${endpoint_shopee_tool}      verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp2}=    Post Request    lolo2    ${endpoint_shopee_my_income}   data=${data_my_income}    headers=${headers}
    Log    ${resp2.request.body}
    Log    ${resp2.json()}
    log    ${resp2.status_code}
    Should Be Equal As Strings    ${resp2.status_code}    201

Update logistics status Shopee thr API
    [Arguments]      ${input_ma_dh}    ${input_order_status}     ${logistics_status}
    Log    update order
    ${data_str}    Set Variable    {"orderSn": "${input_ma_dh}", "orderStatus": "${input_order_status}"}
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${endpoint_shopee_tool}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_shopee_update_order_status}   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    #
    Log    update logistic
    ${data_logistic}    Set Variable    {"orderSn": "${input_ma_dh}", "logisticsStatus":"${logistics_status}"}
    Log    ${data_logistic}
    Create Session    lolo2    ${endpoint_shopee_tool}      verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp2}=    Post Request    lolo2    ${endpoint_shopee_update_logistics}   data=${data_logistic}    headers=${headers}
    Log    ${resp2.request.body}
    Log    ${resp2.json()}
    log    ${resp2.status_code}
    Should Be Equal As Strings    ${resp2.status_code}    200

Delete shoppee integration thr API
    [Arguments]   ${input_shopee}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Delete Request    lolo    /shopee/${get_shopee_channel_id}?kvuniqueparam=2020
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Clone all product from KV
    [Arguments]     ${shop_shopee}
    ${get_retailer_id}      Get RetailerID
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}    Set Variable   {"retailerId":${get_retailer_id} ,"shopId":${get_identitykey_id}}
    Log    ${data}
    Create Session    lolo1    ${endpoint_shopee_tool}      verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${headers}    Create Dictionary    Content-Type=application/json
    ${resp1}=    Post Request    lolo1    /api/products/cloneFromKv   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200

Remove all items by shop
    [Arguments]     ${input_shopee}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}    Set Variable   {"shopid":${get_identitykey_id}}
    Log    ${data}
    Create Session    lolo1    ${endpoint_shopee_tool}      verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${headers}    Create Dictionary    Content-Type=application/json
    ${resp1}=    Post Request    lolo1    /api/v1/items/remove_all   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200

Create product normal
    [Arguments]     ${input_shopee}      ${item_sku}     ${ten_sp}     ${gia_ban}    ${ton}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}    Set Variable   {"shopId":${get_identitykey_id},"itemSku":"${item_sku}","name":"${ten_sp}","price":${gia_ban},"stock":${ton},"status":"NORMAL","hasVariation":false}
    Log    ${data}
    Create Session    lolo1    ${endpoint_shopee_tool}      verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${headers}    Create Dictionary    Content-Type=application/json
    ${resp1}=    Post Request    lolo1    /api/products   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200

Create product variation
    [Arguments]     ${input_shopee}      ${item_sku}     ${ten_item}     ${gia_ban}    ${ton}    ${var_sku1}   ${ten_var1}   ${gia_ban_Var1}   ${ton_var1}   ${var_sku2}   ${ten_var2}   ${gia_ban_Var2}   ${ton_var2}
    ${get_retailer_id}      Get RetailerID
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}    Set Variable   {"shopId":${get_identitykey_id},"itemSku":"${item_sku}","name":"${ten_item},"price":${gia_ban},"stock":${ton}"retailerId":${get_retailer_id},"hasVariation":true,"status":"NORMAL","variations":[{"variationSku":"${var_sku1}","name":"${ten_var1}","price":${gia_ban_Var1},"stock":${ton_var1}},{"variationSku":"${var_sku2}","name":"${ten_var2}","price":${gia_ban_Var2},"stock":${ton_var2}}]}
    Log    ${data}
    Create Session    lolo1    ${endpoint_shopee_tool}      verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${headers}    Create Dictionary    Content-Type=application/json
    ${resp1}=    Post Request    lolo1    /api/products   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200

Get item sku shopee by kv product sku
    [Arguments]     ${input_shopee}    ${input_ma_hh}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${endpoint_product_shopee}      StringFormat.Format String     ${endpoint_product_shopee}    ${get_shopee_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_shopee}     URL=${CHANNEL_API}
    ${get_item_sku}      Get data from response json    ${get_resp}    $..Data[?(@.KvProductSku=='${input_ma_hh}')].ItemSku
    Return From Keyword       ${get_item_sku}

Remove normal product
    [Arguments]     ${input_shopee}    ${input_ma_hh}
    ${get_item_id}      Get item id in Shopee by product code thr API    ${input_shopee}    ${input_ma_hh}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}    Set Variable   {"shopid":${get_identitykey_id},"item_id":${get_item_id}}
    Log    ${data}
    Create Session    lolo1    ${endpoint_shopee_tool}      verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${headers}    Create Dictionary    Content-Type=application/json
    ${resp1}=    Post Request    lolo1    /api/products   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200

Assert get item id in Shopee by kv product code succeed
    [Arguments]     ${input_shopee}     ${input_product}
    ${get_item_id}    ${get_parent_item_id}    ${get_item_sku_id}    Get item id, parent item id and item sku in Shopee by Kv Product Sku thr API    ${input_shopee}      ${input_product}
    Should Not Be Equal As Strings    ${get_item_id}    0
    Return From Keyword    ${get_item_id}   ${get_parent_item_id}

Create list audit trail for map product Shopee
    [Arguments]     ${input_shopee}      ${ma_hh}      ${ma_hh_shopee}
    ${get_item_id}   ${get_parent_item_id}      Wait Until Keyword Succeeds    10x    2x   Assert get item id in Shopee by kv product code succeed    ${input_shopee}      ${ma_hh}
    ${list_audit}     Create List     Thêm mới liên kết hàng hóa: <br/>Shopee shop: ${input_shopee} <br/>- <a href='#/Products?code=${ma_hh}' target='_blank'>${ma_hh}</a> liên kết với <a href='https://banhang.test-stable.vn/portal/product/${get_parent_item_id}' target='_blank'>${get_item_id}</a> - ${ma_hh_shopee}<br/>
    Log    ${list_audit}
    Return From Keyword    ${list_audit}

Check status order and status delivery Shopee
    [Arguments]     ${list_trangthai_shopee}
    ${get_length}   Get Length    ${list_trangthai_shopee}
    ${end_status}     Minus     ${get_length}   1
    ${end_status}   Replace floating point    ${end_status}
    Log   check trạng thái đơn hàng, vận đơn
    ${result_trangthai_hoadon}      Run Keyword If      '${list_trangthai_shopee[${end_status}]}'=='READY_TO_SHIP'    Set Variable    Chưa giao hàng      ELSE     Set Variable    Đang xử lý
    ${result_trangthai_vandon}      Run Keyword If      '${list_trangthai_shopee[${end_status}]}'=='READY_TO_SHIP'    Set Variable   Chưa giao hàng    ELSE IF      '${list_trangthai_shopee[${end_status}]}'=='CANCELLED'     Set Variable    Đang chuyển hoàn    ELSE IF     '${list_trangthai_shopee[${end_status}]}'=='SHIPPED' or '${list_trangthai_shopee[${end_status}]}'=='TO_CONFIRM_RECEIVE'    Set Variable   Đang giao hàng    ELSE IF   '${list_trangthai_shopee[${end_status}]}'=='COMPLETED'      Set Variable   Giao thành công
    ${result_status_vandon}      Run Keyword If      '${result_trangthai_vandon}'=='Đang lấy hàng'    Set Variable    7   ELSE IF      '${result_trangthai_vandon}'=='Đã lấy hàng'    Set Variable   9   ELSE IF     '${result_trangthai_vandon}'=='Đang giao hàng'    Set Variable   2    ELSE IF   '${result_trangthai_vandon}'=='Giao thành công'     Set Variable   3      ELSE    Set Variable    4
    Return From Keyword    ${result_trangthai_hoadon}       ${result_trangthai_vandon}      ${result_status_vandon}

Get item information via shopee api
    [Arguments]    ${item_id}
    ${timestamp}=    get timestamp
    ${sign}=    get signature shopee    /api/v2/product/get_item_base_info    ${shopee_api_partner_id}   ${shopee_api_secret_key}   ${timestamp}    ${shopee_bearer_token}  ${shopee_api_shop_id}
    ${params}=      Create Dictionary
    ...     partner_id=${shopee_api_partner_id}
    ...     timestamp=${timestamp}
    ...     access_token=${shopee_bearer_token}
    ...     shop_id=${shopee_api_shop_id}
    ...     sign=${sign}
    ...     item_id_list=${item_id}
    Create Session    API    ${shopee_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=    Get Request    API   /api/v2/product/get_item_base_info   params=${params}    #headers=${headers}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Get item model list via shopee api
    [Arguments]    ${item_id}
    ${timestamp}=    get timestamp
    ${sign}=    get signature shopee    /api/v2/product/get_model_list    ${shopee_api_partner_id}   ${shopee_api_secret_key}   ${timestamp}    ${shopee_bearer_token}  ${shopee_api_shop_id}
    ${params}=      Create Dictionary
    ...     partner_id=${shopee_api_partner_id}
    ...     timestamp=${timestamp}
    ...     access_token=${shopee_bearer_token}
    ...     shop_id=${shopee_api_shop_id}
    ...     sign=${sign}
    ...     item_id=${item_id}
    Create Session    API    ${shopee_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=    Get Request    API   /api/v2/product/get_model_list   params=${params}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

API GET thông tin hàng hóa trên sàn Shopee
    [Arguments]     ${shopee_shop}     ${sku_sp_san}      # có thể truyền tên HH hoặc mã ID sản phẩm
    ${ChannelId}     get shopee channel id and identitykey id thr api     ${shopee_shop}
    ${ChannelId}    set variable     ${ChannelId}[0]
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}  accept=application/json
    ${path}          catenate    /omnichannel/getproductbychannelid?ChannelId=${ChannelId}&BranchId=${BRANCH_ID}&channelType=1&%24top=20&%24skip=0&ItemSku=${sku_sp_san}
    Create Session    API    ${CHANNEL_API}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     get Request    API    ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee
    [Documentation]    ADD mapping hàng hóa tại danh sách hàng liên kết
    [Arguments]     ${ma_Sku_sp_san}      ${ma_hh_KV}
    ${ChannelId}     get shopee channel id and identitykey id thr api     ${shopee_shop}
    ${ChannelId}    set variable     ${ChannelId}[0]
#    ${get_map_id}   ${get_item_id}    ${get_parent_item_id}    Get map id, item id, parent item id in Shopee by item sku thr API    ${shopee_shop}    ${ma_Sku_sp_san}
    ${response}    API GET thông tin hàng hóa trên sàn Shopee      ${shopee_shop}    ${ma_Sku_sp_san}
    ${get_map_id}     set variable     ${response.json()['Data'][0]['Id']}
    ${get_item_id}     set variable     ${response.json()['Data'][0]['ItemId']}
    ${get_parent_item_id}     set variable     ${response.json()['Data'][0]['ParentItemId']}
    ${ten_sp_tren_san}    get value from json      ${response.json()}    $.Data..ItemName
    ${ItemId}    get value from json      ${response.json()}    $.Data..ItemId
    ${ten_sp_tren_san}    set variable     ${ten_sp_tren_san}[0]
    ${ItemId}      set variable if     ${ItemId}    ${ItemId}[0]     0
    run keyword if       '${ItemId}'=='0'    Fail    Hàng hóa trên sàn có '${ma_Sku_sp_san}' không tồn tại
    ${retailerID}    get retailerid
    ${kv_pr_id}    get product id     ${ma_hh_KV}
    ${ten_hh_kv}    ${none}    get product name and price frm api     ${ma_hh_KV}
    ${body}    catenate    {"ChannelProduct":{"BasePrice":0,"Price":0,"OnHand":0,"OnOrder":0,"Reserved":0,"EditChannelUrl":"https://banhang.shopee.vn/portal/product/${get_item_id}","Id":"${get_map_id}","ItemId":"${get_item_id}","ItemName":"${ten_sp_tren_san}","ItemSku":"${ma_Sku_sp_san}","ParentItemId":"${get_item_id}","ChannelType":2,"Type":1,"RetailerId":${retailerID},"RetailerCode":"${RETAILER_NAME}","BranchId":${branch_id},"ChannelId":${ChannelId},"IsConnected":false,"KvProductId":${kv_pr_id},"KvProductSku":"${ma_hh_KV}","ErrorMessage":"","Status":"UNLIST","isSearch":true,"productSearchParam":"${ma_hh_KV}","KvProductFullName":"${ten_hh_kv}"}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     branchid=${BRANCH_ID}   accept=application/json
    Create Session    session1    ${CHANNEL_API}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /omnichannel/addproductandmapping?kvuniqueparam=2020    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Xóa mapping HH Shopee bằng sản phẩm trên sàn
    [Documentation]     CHÚ Ý SAU kyeword này sẽ tắt tự động mapping hh, vì không tắt mapping hh không xóa được mapping hh nếu trừng SKU
    [Arguments]     ${shopee_shop}     ${ma_Sku_sp_san}
    Lấy thông tin cấu hình thiết lập                                shopee
    Tùy chỉnh đồng bộ mapping hàng hóa                              shopee              auto_mapping_product=${False}
    ${ChannelId}     get shopee channel id and identitykey id thr api     ${shopee_shop}
    ${ChannelId}    set variable     ${ChannelId}[0]
    ${get_map_id}   ${get_item_id}    ${get_parent_item_id}    Get map id, item id, parent item id in Shopee by item sku thr API    ${shopee_shop}    ${ma_Sku_sp_san}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${ma_Sku_sp_san}
    ${get_product_kv_id}    get value from json     ${resp.json()}    $.Data..KvProductId
    ${data_str}    Set Variable     {"ChannelId":${ChannelId},"KvProductId":${get_product_kv_id}[0],"ChannelProductId":${get_item_id}}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     branchid=${BRANCH_ID}     retailer=${RETAILER_NAME}     accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo     /omnichannel/deleteProductMapping?kvuniqueparam=2020   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${ma_Sku_sp_san}
    should contain     ${resp.text}     "KvProductSku":""

Chọn bảng giá đồng bộ theo chi nhánh shopee
    [Documentation]
    [Arguments]     ${shopee_shop}    ${ten_chi_nhanh}     ${ten_bang_gia}
    ${ChannelId}     get shopee channel id and identitykey id thr api     ${shopee_shop}
    ${branch_id}    get branchid by branchname    ${ten_chi_nhanh}
    ${data_str}    set variable     {"ShopeeApp":{"Id":353581,"Name":"kiotviet_test2021","Type":2,"BranchId":1365812,"BranchName":"Chi nhánh trung tâm","RetailerId":1139555,"IsActive":true,"BasePriceBookId":1306871,"IsSyncOrder":true,"IsSyncOnHand":true,"IsSyncPrice":true,"IsAutoMappingSKU":false,"IsAutoDeleteMapping":false,"SyncOnHandFormula":1,"IsAutoMappingProduct":true,"IsApplyAllFormula":false,"OmniChannelAuth":{"Id":478230},"OmniChannelSchedules":[{"Id":833401,"NextRun":"2022-08-05T15:38:46.9166667+07:00","IsRunning":false,"Type":4},{"Id":833402,"NextRun":"2022-08-08T14:04:11.6633333+07:00","LastSync":"2022-08-08T07:01:11.5466667+07:00","IsRunning":false,"Type":5},{"Id":833404,"NextRun":"2022-08-05T15:33:46.9166667+07:00","IsRunning":false,"Type":2},{"Id":833405,"NextRun":"2022-08-08T14:26:29.2130000+07:00","LastSync":"2022-08-08T08:59:26.5660000+07:00","IsRunning":false,"Type":1},{"Id":834824,"NextRun":"2022-08-08T10:26:15.9533333+07:00","IsRunning":false,"Type":3}],"OmniChannelSettings":{"IsConfirmReturning":true,"IsAutoSyncBatchExpire":false,"IsApplyAllBatchExpire":false,"SyncOrderFormulaType":2,"SyncOrderFormulaDateTime":"2022-08-04T23:59:59+07:00"},"TotalProductConnected":0,"PlatformId":1,"IdentityKey":"39732564","SyncOrderFormula":0,"IsExpireWarning":false,"RegisterDate":"2022-08-08T15:13:48.5766667+07:00"},"IsSyncOrder":true,"IsSyncOnHand":true,"IsSyncPrice":true,"AuthId":${auth_id}}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     branchid=${BRANCH_ID}     retailer=${RETAILER_NAME}    accept=application/json
    Create Session    SS1    ${CHANNEL_API}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    SS1     /shopee   data=${data_str}    headers=${headers}

Xóa hàng hóa trên shopee
    [Arguments]     ${item_id}
    ${timestamp}=   get timestamp
    ${sign}=        get signature shopee    /api/v2/product/delete_item    ${shopee_api_partner_id}   ${shopee_api_secret_key}   ${timestamp}    ${shopee_bearer_token}  ${shopee_api_shop_id}
    ${headers}=     Create Dictionary
    ${params}=      Create Dictionary
    ...     partner_id=${shopee_api_partner_id}
    ...     timestamp=${timestamp}
    ...     access_token=${shopee_bearer_token}
    ...     shop_id=${shopee_api_shop_id}
    ...     sign=${sign}
    ${data}         set variable    {"item_id": ${item_id}}
    log    ${params}
    Create Session    API    ${shopee_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=    Post Request    API   /api/v2/product/delete_item   params=${params}    data=${data}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}