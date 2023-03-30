*** Settings ***
Resource          api_access.robot
Resource          api_danhmuc_hanghoa.robot
Library           DateTime
Library           ../Common/Lib/authorize.py
Resource          ../Api/api_thietlap.robot

*** Variables ***
${endpoint_lazada}      /lazadas
${endpoint_mapping_lazada}      /omnichannel/addproductandmapping?kvuniqueparam=2020
${endpoint_product_lazada}    /omnichannel/getproductbychannelid?ChannelId={0}&BranchId={1}&channelType=1
#${endpoint_lazada_tool}    https://kvpos.com:55023
${endpoint_lazada_client_sku}     /skus?%24inlinecount=allpages&%24top=1000&%24filter=UserId+eq+%27lazada3%40gmail.com%27
${endpoint_lazada_client_order}     /Orders?%24inlinecount=allpages&%24top=10&%24orderby=CreateAt+desc&%24filter=startswith(OrderNumber%2C%27{0}%27)
${endpoint_delete_mapping}    /omnichannel/deleteProductMapping?kvuniqueparam=2020

*** Keywords ***
Lọc hàng hóa theo trạng thái sàn lazada
    [Documentation]     Tất cả = all,    Đã liên kết thì IsConnected=true, chưa liên kết    IsConnected=false
    [Arguments]    ${shop_name}    ${trang_thai_lien_ket}    # ${trang_thai_lien_ket} = true hoặc false
    ${channel_id}    get lazada channel id thr api     ${shop_name}
    ${path_1}    set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=2&IsConnected=${trang_thai_lien_ket}
    ${path_2}    set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=2
    ${path}    set variable if     '${trang_thai_lien_ket}'!='all'      ${path_1}      ${path_2}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Post webhook Lazada
    [Arguments]    ${order_number}
    ${data_str}     set variable    { "shop_id": 0, "identity_key":"3", "channel_type":1, "code": 3, "data": { "ordersn": "${order_number}", "status": "ready_to_ship" } }
    ${headers}    Create Dictionary    Content-Type=application/json;charset=UTF-8
    Create Session    lolo      https://webhook.kiotonline.com/api        verify=True   timeout=${timeout}     max_retries=${max_retries}
    FOR      ${time}     IN RANGE      5
        ${resp}=    Post Request    lolo    /webhook      data=${data_str}    headers=${headers}
        Exit For Loop If    '${resp.status_code}'=='200'
    END
    Log    ${resp.request.body}
    log    ${resp.status_code}
    log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200

Tạo phí Lazada
    [Documentation]     &{fee_dict} là 1 dict đc tạo như sau:    &{fee_dict}    create dictionary    13=2000    286=1000    445=8000
    ...    Với ví dụ trên thì 13 là fee_name và 2000 = Amount    (giá trị tiền của loại phí)
    [Arguments]    ${order_number}    &{fee_dict}    #
    @{fee_data}    create list
    FOR     ${i}    IN     &{fee_dict}
        ${fee_body}     set variable     { "OrderNo": "${order_number}", "OrderItemNo": "123213123", "TransactionDate": "2021-12-23", "Amount": "${i}[1]", "TransactionType": "Orders-Marketing Fees", "FeeName": "Promotional Charges Vouchers", "FeeType": "${i}[0]" }
        append to list    ${fee_data}    ${fee_body}
    END
    ${fee_data}    convert list to string     ${fee_data}
    log    ${fee_data}
    ${data_str}     set variable    { "transactions": [ ${fee_data} ] }
    ${headers}    Create Dictionary    Content-Type=application/json;charset=UTF-8
    Create Session    lolo      ${endpoint_lazada_tool}        verify=True       max_retries=${max_retries}
    FOR      ${time}     IN RANGE      5
        ${resp}=    Post Request    lolo    /finance/transaction/details/post      data=${data_str}    headers=${headers}
        Exit For Loop If    '${resp.status_code}'=='200'
    END
    Log    ${resp.request.body}
    log    ${resp.status_code}
    log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200

Get lazada channel id thr API
    [Arguments]     ${input_shop_lazada}
    ${jsonpath_id_lzd}    StringFormat.Format String    $..Data[?(@.Name=~'{0}')].Id    ${input_shop_lazada}
    ${get_channel_lzd_id}    Get data from API    ${endpoint_lazada}    ${jsonpath_id_lzd}  URL=${CHANNEL_API}
    run keyword if     '${get_channel_lzd_id}'=='0'    FAIL    Kiểm tra lại kết nối shop
    Return From Keyword    ${get_channel_lzd_id}

Delete lazada integration thr API
    [Arguments]   ${input_shop_lazada}
    ${get_channel_lzd_id}     Get lazada channel id thr API   ${input_shop_lazada}
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Delete Request    lolo    /lazada/${get_channel_lzd_id}?kvuniqueparam=2020
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Get id and item id in Lazada by item sku thr API
    [Arguments]     ${input_shop_lzd}    ${input_ma_hh_lzd}
    ${get_channel_id}   Get lazada channel id thr API      ${input_shop_lzd}
    ${endpoint_product_lazada}      StringFormat.Format String     ${endpoint_product_lazada}    ${get_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_lazada}     URL=${CHANNEL_API}
    ${get_item_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemSku=='${input_ma_hh_lzd}')].ItemId
    ${get_map_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemSku=='${input_ma_hh_lzd}')].Id
    Return From Keyword   ${get_item_id}      ${get_map_id}

Get id and item id in Lazada by item name kv thr API
    [Arguments]     ${input_shop_lzd}    ${input_ten_hh_lzd}
    ${get_channel_id}   Get lazada channel id thr API      ${input_shop_lzd}
    ${endpoint_product_lazada}      StringFormat.Format String     ${endpoint_product_lazada}    ${get_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_lazada}     URL=${CHANNEL_API}
    ${get_item_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemName=='${input_ten_hh_lzd}')].ItemId
    ${get_map_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemName=='${input_ten_hh_lzd}')].Id
    ${get_parent_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemName=='${input_ten_hh_lzd}')].ParentItemId
    Return From Keyword   ${get_item_id}      ${get_map_id}     ${get_parent_id}

Mapping product with Lazada thr API
    [Arguments]   ${input_shop_lzd}    ${input_ma_hh_lzd}   ${input_product}   ${item_sku}  ${input_product_name}=default
    ${get_item_id}  ${get_map_id}   ${get_parent_id}      Get id and item id in Lazada by item name kv thr API      ${input_shop_lzd}    ${input_ma_hh_lzd}
    ${get_channel_id}   Get lazada channel id thr API      ${input_shop_lzd}
    ${get_product_id}   Get product id thr API    ${input_product}
    ${get_retailer_id}    Get RetailerID
    ${data_str}    Set Variable     {"ChannelProduct":{"BasePrice":0,"Price":0,"OnHand":0,"OnOrder":0,"Reserved":0,"EditChannelUrl":"https:\/\/sellercenter.lazada.vn\/product\/publish\/edit\/${get_parent_id}","Id":"${get_map_id}","ItemId":"${get_item_id}","ItemName":"${input_product_name}","ItemSku":"${item_sku}","ItemImages":[],"ParentItemId":"${get_parent_id}","ChannelType":1,"Type":1,"RetailerId":${get_retailer_id},"RetailerCode":"${RETAILER_NAME}","BranchId":${BRANCH_ID},"ChannelId":${get_channel_id},"IsConnected":false,"ModifiedDate":"","KvProductId":${get_product_id},"KvProductSku":"${input_product}","ErrorMessage":"","Status":"active","isSearch":true,"productSearchParam":"${input_product}","KvProductFullName":"${input_product_name}"}}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;  accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_mapping_lazada}   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Get list sku by product code thr API
    [Arguments]     ${input_shop_lzd}     ${list_product}
    ${get_channel_id}   Get lazada channel id thr API      ${input_shop_lzd}
    ${endpoint_product_lazada}      StringFormat.Format String     ${endpoint_product_lazada}    ${get_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_lazada}     URL=${CHANNEL_API}
    ${list_sku}   Create List
    FOR    ${item_product}     IN ZIP      ${list_product}
        ${get_item_sku}      Get data from response json    ${get_resp}    $..Data[?(@.KvProductSku=='${item_product}')].ItemSku
        Append To List     ${list_sku}    ${get_item_sku}
    END
    Log    ${list_sku}
    Return From Keyword   ${list_sku}

Add new price for sku in lazada client thr API
    [Arguments]     ${input_sku}    ${input_price}
    ${data_str}     Set Variable    {"Sku":{"UserId":"lazada4@gmail.com","Sku":"${input_sku}","Price":${input_price}}}
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json;charset=UTF-8
    Create Session    lolo    ${endpoint_lazada_tool}      verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    /skus   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    204

Update price for sku in lazada client thr API
    [Arguments]     ${input_id_sku}   ${input_sku}    ${input_price}
    ${get_cur}    Get Current Date     result_format=%Y-%m-%d
    ${data_str}     Set Variable    {"Sku":{"Id":${input_id_sku},"Sku":"${input_sku}","Price":${input_price},"CreateAt":"${get_cur}","UserId":"lazada4@gmail.com"}}
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json;charset=UTF-8    Accept=application/json, text/plain, */*
    Create Session    lolo    ${endpoint_lazada_tool}      verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    /skus   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    204

Get list id of sku in lazada client thr API
    [Arguments]   ${list_sku}
    ${header}    Create Dictionary    Accept=application/json, text/javascript, */*; q=0.01
    ${params}    Create Dictionary    format=json
    Create Session    lzd    ${endpoint_lazada_tool}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    RequestsLibrary.Get Request    lzd    ${endpoint_lazada_client_sku}    params=${params}    headers=${header}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${list_id}      Create List
    FOR      ${item_sku}     IN ZIP    ${list_sku}
        ${get_all_id_sku}    Get raw data from response json    ${resp.json()}     $..Data[?(@.Sku=='${item_sku}')].Id
        ${length}     Get Length    ${get_all_id_sku}
        ${index}      Minus and replace floating point    ${length}   1
        Run Keyword If    ${index}<0    Append To List    ${list_id}      0    ELSE      Append To List      ${list_id}      ${get_all_id_sku[${index}]}
    END
    Log    ${list_id}
    Return From Keyword    ${list_id}

Change price sku in lazada client thr API
    [Documentation]      Tạo bằng sản phẩm trên KV, đã có liên kết với sản phẩm trên sàn
    [Arguments]     ${input_shop_lzd}     ${list_product}     ${list_price}
    ${list_sku}     Get list sku by product code thr API    ${input_shop_lzd}     ${list_product}
    ${list_id}    Get list id of sku in lazada client thr API    ${list_sku}
    FOR    ${item_id}      ${item_sku}     ${item_price}     IN ZIP    ${list_id}    ${list_sku}   ${list_price}
         Run Keyword If    ${item_id}==0   Add new price for sku in lazada client thr API    ${item_sku}     ${item_price}   ELSE      Update price for sku in lazada client thr API    ${item_id}      ${item_sku}     ${item_price}
    END
    Return From Keyword     ${list_sku}

Change price sku in lazada client thr API by lazada product
    [Documentation]     tạo bằng sản phẩm trên sàn, chưa có liên kết hàng hoá với K
    ...    phù hợp dùng tạo đơn hàng lỗi (khi mặt hàng trên sàn chưa liên kết với hàng hoá trên KV)
    [Arguments]     ${input_shop_lzd}     ${list_sku_sp_tren_san}     ${list_price}
    ${list_id}    Get list id of sku in lazada client thr API    ${list_sku_sp_tren_san}
    FOR    ${item_id}      ${item_sku}     ${item_price}     IN ZIP    ${list_id}    ${list_sku_sp_tren_san}   ${list_price}
         Run Keyword If    ${item_id}==0   Add new price for sku in lazada client thr API    ${item_sku}     ${item_price}   ELSE      Update price for sku in lazada client thr API    ${item_id}      ${item_sku}     ${item_price}
    END
    Return From Keyword     ${list_sku_sp_tren_san}

Tạo đơn đặt hàng Lazada qua API
    [Arguments]    ${list_sku_san_pham}    ${oder_status}    ${khu_vuc}=Viet Nam    ${ShippingFee}=0        ${VoucherSeller}=${EMPTY}
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${ten_kh}       catenate    AUTO_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    ${length}     Get Length    ${list_sku_san_pham}
    ${order_number}     Generate Random String      5     [NUMBERS]
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
         Append To List     ${data_item}     {"OrderItemId":"","Sku":"${list_sku_san_pham[${index}]}","ShippingType":"dropshipping","Status":"${oder_status}","ShipmentProvider":"","VoucherSeller":"${VoucherSeller}"}
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${data_str}    Set Variable    {"Order":{"OrderNumber":"${order_number}","AddressBilling":{"FirstName":"${ten_kh}","LastName":"","Phone":"${dien_thoai}"},"AddressShipping":{"FirstName":"${ten_kh}","LastName":"","Address1":"${dia_chi}","Ward":"${phuong_xa}","Region":"${khu_vuc}","Phone":"${dien_thoai}"},"ShippingFee":"${ShippingFee}","WarehouseCode":"dropshipping","OrderItems":[${data_item}],"UserId":"lazada4@gmail.com"}}
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json;charset=UTF-8
    Create Session    lolo      ${endpoint_lazada_tool}        verify=True   timeout=${timeout}     max_retries=${max_retries}
    FOR      ${time}     IN RANGE      5
        ${resp}=    Post Request    lolo    /Orders   data=${data_str}    headers=${headers}
        Exit For Loop If    '${resp.status_code}'=='204'
    END
    Log    ${resp.request.body}
    log    ${resp.status_code}
    log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    204
    ${info}    create dictionary
    ...    ten_kh=${ten_kh}
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_lazada=${order_number}
    [Return]    ${info}

Tạo event time cho đơn hàng lazada qua API
    [Arguments]      ${ma_dh}
    ${event_time}     get timestamp
    ${event_time}      set variable       ${event_time}000
    ${data_str}      set variable     {"OrderId":${ma_dh},"Result":"{\\"not_success\\":false,\\"success\\":true,\\"module\\":[{\\"package_detail_info_list\\":[{\\"ofc_package_id\\":\\"FP013311354810608\\",\\"tracking_number\\":\\"LMP0170330636VNA\\",\\"logistic_detail_info_list\\":[{\\"status_code\\":\\"1200\\",\\"proof_images\\":[],\\"detail_type\\":\\"ready_to\\",\\"receive_time\\":0,\\"description\\":\\"Kiệnhàngcủabạnđãhoàntấtđónggóivàsẵnsàngbàngiaochođơnvịvậnchuyển\\",\\"title\\":\\"Hoàntấtđónggói\\",\\"event_time\\":${event_time}}]}]}],\\"error_code\\":{},\\"repeated\\":false,\\"retry\\":false}"}
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo      ${endpoint_lazada_tool}        verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    /order/createUpdateOrderTrace    data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]       ${event_time}

get purchase_date hóa đơn
    [Arguments]    ${ma_hd_kv}
    ${response}        Lấy thông tin hóa đơn       ${ma_hd_kv}
    ${purchase_date}    get data from response json     ${response.json()}       $.PurchaseDate
    ${purchase_date}    Convert Date    ${purchase_date}    result_format=epoch    date_format=%Y-%m-%dT%H:%M:%S.%f0%z
    log    ${purchase_date}
    [Return]        ${purchase_date}

Create order Lazada
    [Arguments]     ${list_sku}   ${ten_kh}   ${sdt}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}
    ${order_number}     Generate Random String      5     [NUMBERS]
    ${length}     Get Length    ${list_sku}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
         Append To List     ${data_item}     {"OrderItemId":"","Sku":"${list_sku[${index}]}","ShippingType":"dropshipping","Status":"pending","ShipmentProvider":""}
    END
    Log     ${data_item}
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${data_str}    Set Variable   {"Order":{"OrderNumber":"${order_number}","AddressBilling":{"FirstName":"${ten_kh}","LastName":"","Phone":"${sdt}"},"AddressShipping":{"FirstName":"${ten_kh}","LastName":"","Address1":"${dia_chi}","Ward":"${phuong_xa}","Region":"${khu_vuc}"},"ShippingFee":"50000","WarehouseCode":"dropshipping","OrderItems":[${data_item}],"UserId":"lazada4@gmail.com"}}
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json;charset=UTF-8
    Create Session    lolo      ${endpoint_lazada_tool}        verify=True   timeout=${timeout}     max_retries=${max_retries}
    FOR      ${time}     IN RANGE      5
        ${resp}=    Post Request    lolo    /Orders   data=${data_str}    headers=${headers}
        Exit For Loop If    '${resp.status_code}'=='204'
    END
    Log    ${resp.request.body}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    204
    Return From Keyword    ${order_number}

Get order id by order number thr API
    [Arguments]     ${order_number}
    ${endpoint_lazada_client_order}   StringFormat.Format String     ${endpoint_lazada_client_order}   ${order_number}
    ${header}    Create Dictionary    Accept=application/json, text/javascript, */*; q=0.01
    ${params}    Create Dictionary    format=json
    Create Session    lzd    ${endpoint_lazada_tool}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    RequestsLibrary.Get Request    lzd    ${endpoint_lazada_client_order}    params=${params}    headers=${header}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${get_oder_id}      Get data from response json    ${resp.json()}    $..Data..OrderId
    Return From Keyword    ${get_oder_id}

Get order id, address shipping id and address billing id by order number thr API
    [Arguments]     ${order_number}
    ${endpoint_lazada_client_order}   StringFormat.Format String     ${endpoint_lazada_client_order}   ${order_number}
    ${header}    Create Dictionary    Accept=application/json, text/javascript, */*; q=0.01
    ${params}    Create Dictionary    format=json
    Create Session    lzd    ${endpoint_lazada_tool}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    RequestsLibrary.Get Request    lzd    ${endpoint_lazada_client_order}    params=${params}    headers=${header}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${get_oder_id}      Get data from response json    ${resp.json()}    $..Data..OrderId
    ${get_shipping_id}      Get data from response json    ${resp.json()}    $..Data..AddressShipping.Id
    ${get_billing_id}      Get data from response json    ${resp.json()}    $..Data..AddressBilling.Id
    Return From Keyword    ${get_oder_id}   ${get_shipping_id}    ${get_billing_id}

Get list order item id by order number thr API
    [Arguments]     ${order_number}     ${list_sku}
    ${endpoint_lazada_client_order}   StringFormat.Format String     ${endpoint_lazada_client_order}   ${order_number}
    ${header}    Create Dictionary    Accept=application/json, text/javascript, */*; q=0.01
    ${params}    Create Dictionary    format=json
    Create Session    lzd    ${endpoint_lazada_tool}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    RequestsLibrary.Get Request    lzd    ${endpoint_lazada_client_order}    params=${params}    headers=${header}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${list_order_item_id}   Create List
    FOR      ${item_sku}   IN ZIP    ${list_sku}
        ${get_oder_item_id}      Get data from response json    ${resp.json()}     $..Data..OrderItems[?(@.Sku=='${item_sku}')].OrderItemId
        Append To List   ${list_order_item_id}     ${get_oder_item_id}
    END
    Log    ${list_order_item_id}
    Return From Keyword    ${list_order_item_id}

Update status order Lazada
    [Arguments]      ${order_number}      ${list_sku}    ${list_price}     ${ten_kh}   ${sdt}    ${dia_chi}    ${phuong_xa}   ${status}       ${khu_vuc}=Việt Nam
    ${get_oder_id}   ${get_shipping_id}    ${get_billing_id}   Get order id, address shipping id and address billing id by order number thr API    ${order_number}
    ${list_order_item_id}     Get list order item id by order number thr API    ${order_number}    ${list_sku}
    ${get_cur}    Get Current Date     result_format=%Y-%m-%d
    ${length}     Get Length    ${list_sku}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
         Append To List     ${data_item}    {"OrderItemId":${list_order_item_id[${index}]},"Sku":"${list_sku[${index}]}","ShippingType":"dropshipping","Status":"${status}","ShipmentProvider":"","ItemPrice":${list_price[${index}]},"OrderId":${get_oder_id}}
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${data_str}    Set Variable     {"Order":{"OrderId":${get_oder_id},"OrderNumber":"${order_number}","OrderItems":[${data_item}],"AddressBillingId":${get_billing_id},"AddressShippingId":${get_shipping_id},"AddressBilling":{"Id":${get_billing_id},"FirstName":"${ten_kh}","LastName":"","Phone":"${sdt}"},"AddressShipping":{"Id":${get_shipping_id},"FirstName":"${ten_kh}","LastName":"","Address1":"${dia_chi}","Ward":"${phuong_xa}","Region":"${khu_vuc}"},"CreateAt":"${get_cur}","UserId":"lazada4@gmail.com","WarehouseCode":"dropshipping"}}
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json;charset=UTF-8      Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    Create Session    lolo      ${endpoint_lazada_tool}        verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    /Orders   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    204

Chuyển Trạng thái đơn hàng Lazada
    [Arguments]     ${ma_don_hang}    ${Status}
    ${ma_don_hang}    convert to string     ${ma_don_hang}
    ${ma_don_hang}     remove string     ${ma_don_hang}     DHLZD_
    ${ma_don_hang}     remove string     ${ma_don_hang}     HDLZD_
    ${resp}    Lấy thông tin đơn hàng vừa tạo trên Lazada App      ${ma_don_hang}
    ###### thông tin đơn
    ${resp}     update value to json     ${resp}     $..Status     ${Status}
    log    ${resp}
    ${OrderNumber}    set variable     ${resp['OrderNumber']}
    ${OrderNumber}    convert to integer     ${OrderNumber}
    ${CreateAt}    set variable     ${resp['CreateAt']}
    ${WarehouseCode}    set variable     ${resp['WarehouseCode']}
    ${AddressBilling}    set variable     ${resp['AddressBilling']}
    ${AddressShipping}    set variable     ${resp['AddressShipping']}
    ${OrderItems}    set variable     ${resp['OrderItems']}
    ########
    ${data}    catenate     {"Order":{"OrderId":${ma_don_hang},"OrderNumber":${OrderNumber},"OrderItems":${OrderItems},"AddressBillingId":${ma_don_hang},"AddressShippingId":${ma_don_hang},"AddressBilling":${AddressBilling},"AddressShipping":${AddressShipping},"CreateAt":"${CreateAt}","ShippingFee":0,"UserId":"lazada4@gmail.com","WarehouseCode":"${WarehouseCode}"}}
    ${data}    replace string     ${data}    '    "
    ${data}    replace string     ${data}    '    "
    Log    ${data}
    ### post request
    ${headers}    Create Dictionary    Content-Type=application/json;charset=UTF-8      Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    Create Session    lolo      ${endpoint_lazada_tool}        verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    /Orders   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    204

Lấy thông tin đơn hàng vừa tạo trên Lazada App
    [Arguments]    ${id_don_hang}
    ${path}    Set Variable     /Orders?%24inlinecount=allpages&%24top=10&%24orderby=CreateAt+desc&%24filter=UserId+eq+%27lazada4%40gmail.com%27
    ${headers}=    Create Dictionary    authority=${endpoint_lazada_tool}    Content-Type=application/json;  accept=application/json
    Create Session    lolo    ${endpoint_lazada_tool}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo    ${path}      headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
     ${data}    get value from json    ${resp.json()}     $..Data[?(@.OrderId==${id_don_hang})]
    [Return]     ${data}[0]

Get item id in Lazada by product SKU code thr API
    [Arguments]     ${input_shop_lazada}    ${input_SKU_lzd_product}
    ${get_channel_id}     Get lazada channel id thr API        ${input_shop_lazada}
    ${endpoint_product_lzd}      StringFormat.Format String     ${endpoint_product_lazada}    ${get_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_lzd}    URL=${CHANNEL_API}
    ${jsonpath_item_id}          Set Variable    $..Data[?(@.ItemSku=='${input_SKU_lzd_product}')].ItemId
    ${jsonpath_parent_item_id}   Set Variable    $..Data[?(@.ItemSku=='${input_SKU_lzd_product}')].ParentItemId
    ${get_item_id}              Get data from response json    ${get_resp}    ${jsonpath_item_id}
    ${get_parent_item_id}       Get data from response json    ${get_resp}    ${jsonpath_parent_item_id}
    Return From Keyword   ${get_item_id}    ${get_parent_item_id}

Get item sku lazada by kv product sku
    [Arguments]     ${input_shop_lazada}    ${input_ma_hh}
    Log    ${input_ma_hh}
    ${get_channel_id}      Get lazada channel id thr API        ${input_shop_lazada}
    ${endpoint_product_lzd}      StringFormat.Format String     ${endpoint_product_lazada}    ${get_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_lzd}    URL=${CHANNEL_API}
    ${get_item_sku}      Get data from response json    ${get_resp}    $..Data[?(@.KvProductSku=='${input_ma_hh}')].ItemSku
    Return From Keyword       ${get_item_sku}

Get item id and parent item id in Lazada by kv product sku
    [Arguments]     ${input_shop_lazada}    ${input_ma_hh}
    ${get_channel_id}      Get lazada channel id thr API        ${input_shop_lazada}
    ${endpoint_product_lzd}      StringFormat.Format String     ${endpoint_product_lazada}    ${get_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_lzd}    URL=${CHANNEL_API}
    ${get_item_id}      Get data from response json    ${get_resp}    $..Data[?(@.KvProductSku=='${input_ma_hh}')].ItemId
    ${get_parent_item_id}      Get data from response json    ${get_resp}    $..Data[?(@.KvProductSku=='${input_ma_hh}')].ParentItemId
    Return From Keyword       ${get_item_id}      ${get_parent_item_id}

Get item id and parent item id in Lazada by kv product name
    [Arguments]     ${input_shop_lazada}    ${input_ten_hh}
    ${get_channel_id}      Get lazada channel id thr API        ${input_shop_lazada}
    ${endpoint_product_lzd}      StringFormat.Format String     ${endpoint_product_lazada}    ${get_channel_id}   ${BRANCH_ID}
    ${get_resp}                 Get Request and return body    ${endpoint_product_lzd}    URL=${CHANNEL_API}
    ${get_item_id}              Get data from response json    ${get_resp}    $..Data[?(@.ItemName=='${input_ten_hh}')].ItemId
    ${get_parent_item_id}       Get data from response json    ${get_resp}    $..Data[?(@.ItemName=='${input_ten_hh}')].ParentItemId
    ${get_item_sku}             Get data from response json    ${get_resp}    $..Data[?(@.ItemName=='${input_ten_hh}')].ItemSku
    Return From Keyword       ${get_item_id}      ${get_parent_item_id}     ${get_item_sku}

Assert get item id by kv product sku succeed
    [Arguments]     ${input_shop_lazada}      ${ma_hh}
    ${get_item_id}      ${get_parent_item_id}      Get item id and parent item id in Lazada by kv product sku      ${input_shop_lazada}      ${ma_hh}
    Should Not Be Equal As Strings    ${get_item_id}    0
    Return From Keyword      ${get_item_id}      ${get_parent_item_id}

Create list audit trail for map product Lazada
    [Arguments]     ${input_shop_lazada}      ${ma_hh}      ${ma_hh_lzd}
    ${get_item_id}      ${get_parent_item_id}    Wait Until Keyword Succeeds    20x    5x   Assert get item id by kv product sku succeed       ${input_shop_lazada}  ${ma_hh}
    ${list_audit}     Create List    Thêm mới liên kết hàng hóa: <br/>Lazada shop: ${input_shop_lazada} <br/>- <a href='#/Products?code=${ma_hh}' target='_blank'>${ma_hh}</a> liên kết với             ${get_item_id}</a> - ${ma_hh_lzd}<br/>
    #${list_audit}     Create List    Thêm mới liên kết hàng hóa: <br/>Lazada shop: ${input_shop_lazada} <br/>- <a href='#/Products?code=${ma_hh}' target='_blank'>${ma_hh}</a> liên kết với <a href='https://sellercenter.lazada.vn/product/publish/edit/${get_parent_item_id}' target='_blank'>${get_item_id}</a> - ${ma_hh_lzd}<br/>
    Log    ${list_audit}
    Return From Keyword    ${list_audit}

Delete product mapping Lazada thr API
    [Arguments]     ${input_shop_lazada}     ${input_product}
    ${get_item_id}      Get item id in Lazada by product SKU code thr API      ${input_shop_lazada}    ${input_product}
    ${get_channel_id}       Get lazada channel id thr API    ${input_shop_lazada}
    ${get_product_id}   Get product id thr API    ${input_product}
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_product_id},"ChannelProductId":${get_item_id}}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;  accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_delete_mapping}   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Delete product mapping Lazada
    [Arguments]     ${input_shop_lazada}     ${input_product}    ${item_id}
    ${get_channel_id}       Get lazada channel id thr API    ${input_shop_lazada}
    ${get_product_id}   Get product id thr API    ${input_product}
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_product_id},"ChannelProductId":${item_id}}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;  accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_delete_mapping}   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Delete product mapping Lazada if mapping is visible thr API
    [Arguments]     ${input_shop_lazada}     ${input_product}
    ${get_item_sku}   Get item sku lazada by kv product sku    ${input_shop_lazada}     ${input_product}
    Run Keyword If    '${get_item_sku}'!='0'   Delete product mapping Lazada thr API    ${input_shop_lazada}     ${input_product}

Check status order and status delivery Lazada
    [Arguments]   ${list_trangthai_lzd}
    ${get_length}   Get Length    ${list_trangthai_lzd}
    ${end_status}     Minus     ${get_length}   1
    ${end_status}   Replace floating point    ${end_status}
    ${result_trangthai_hoadon}      Run Keyword If      '${list_trangthai_lzd[${end_status}]}'=='shipped' or '${list_trangthai_lzd[${end_status}]}'=='ready_to_ship' or '${list_trangthai_lzd[${end_status}]}'=='delivered' or '${list_trangthai_lzd[${end_status}]}'=='failed_delivery' or '${list_trangthai_lzd[${end_status}]}'=='shipped_back' or '${list_trangthai_lzd[${end_status}]}'=='shipped_back_failed' or '${list_trangthai_lzd[${end_status}]}'=='package_scrapped' or '${list_trangthai_lzd[${end_status}]}'=='lost_by_3pl' or '${list_trangthai_lzd[${end_status}]}'=='damaged_by_3pl'     Set Variable    Đang xử lý   ELSE IF     '${list_trangthai_lzd[${end_status}]}'=='canceled'     Set Variable    Đã hủy     Đang xử lý   ELSE IF      '${list_trangthai_lzd[${end_status}]}'=='shipped_back_success'      Set Variable    Hoàn thành
    ${result_trangthai_vandon}      Run Keyword If       '${list_trangthai_lzd[${end_status}]}'=='ready_to_ship'    Set Variable    Đã lấy hàng    ELSE IF     '${list_trangthai_lzd[${end_status}]}'=='shipped'    Set Variable   Đang giao hàng    ELSE IF   '${list_trangthai_lzd[${end_status}]}'=='delivered'      Set Variable   Giao thành công       ELSE IF      '${list_trangthai_lzd[${end_status}]}'=='failed_delivery'    Set Variable    Đang chuyển hoàn  ELSE IF      '${list_trangthai_lzd[${end_status}]}'=='shipped_back'    Set Variable    Đang chuyển hoàn ELSE IF      '${list_trangthai_lzd[${end_status}]}'=='shipped_back_failed'    Set Variable    Đang chuyển hoàn  ELSE IF      '${list_trangthai_lzd[${end_status}]}'=='package_scrapped'    Set Variable    Đang chuyển hoàn  ELSE IF      '${list_trangthai_lzd[${end_status}]}'=='lost_by_3pl'    Set Variable    Đang chuyển hoàn  ELSE IF      '${list_trangthai_lzd[${end_status}]}'=='damaged_by_3pl'    Set Variable    Đang chuyển hoàn ELSE IF      '${list_trangthai_lzd[${end_status}]}'=='canceled'    Set Variable    Đã hủy  ELSE    Set Variable    Đang chuyển hoán
    ${result_status_vandon}      Run Keyword If      '${result_trangthai_vandon}'=='Đang lấy hàng'    Set Variable    7   ELSE IF      '${result_trangthai_vandon}'=='Đã lấy hàng'    Set Variable   9   ELSE IF     '${result_trangthai_vandon}'=='Đang giao hàng'    Set Variable   2    ELSE IF   '${result_trangthai_vandon}'=='Giao thành công'     Set Variable   3  ELSE IF   '${result_trangthai_vandon}'=='Đang chuyển hoàn'     Set Variable   4    ELSE    Set Variable    5
    Return From Keyword    ${result_trangthai_hoadon}       ${result_trangthai_vandon}      ${result_status_vandon}

Get item information via lazada api
    [Arguments]      ${item_id}      ${seller_sku}
    ${timestamp}     get milli timestamp
    ${path}          catenate    /product/item/get
    ${param}         catenate    access_token=${lazada_access_token}&app_key=${lazada_app_key}&item_id=${item_id}&seller_sku=${seller_sku}&sign_method=${lazada_sign_method}&timestamp=${timestamp}
    ${sign}          get signature lazada    ${path}    ${param}    ${lazada_secret_key}
    ${param}         catenate    ${param}&sign=${sign}
    Create Session    API    ${lazada_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     get Request    API   ${path}?${param}
    Should Be Equal As Strings    ${response.status_code}    200
    log    ${response.text}
    [Return]    ${response}

Xóa sản phẩm trên sàn Lazada
    [Arguments]      ${item_id}      ${seller_sku}
    ${timestamp}     get milli timestamp
    ${path}          catenate    /product/remove
    ${param}         catenate    access_token=${lazada_access_token}&app_key=${lazada_app_key}&seller_sku_list=["SkuId_${item_id}_${seller_sku}"]&sign_method=${lazada_sign_method}&timestamp=${timestamp}
    ${sign}          get signature lazada    ${path}    ${param}    ${lazada_secret_key}
    ${param}         catenate    ${param}&sign=${sign}
    Create Session    API    ${lazada_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API   ${path}?${param}
    Should Be Equal As Strings    ${response.status_code}    200
    log    ${response.text}
    [Return]    ${response}

API GET thông tin hàng hóa trên sàn Lazada
    [Arguments]     ${lazada_shop}     ${sku_sp_san}      # có thể truyền tên HH hoặc mã ID sản phẩm
    ${ChannelId}     get lazada channel id thr api     ${lazada_shop}
    ${headers}     Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;      retailer=${RETAILER_NAME}   branchid=${BRANCH_ID}   accept=application/json
    ${path}          catenate    /omnichannel/getproductbychannelid?ChannelId=${ChannelId}&BranchId=${BRANCH_ID}&channelType=1&%24top=20&%24skip=0&ItemSku=${sku_sp_san}
    Create Session    API    ${CHANNEL_API}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     get Request    API    ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada
    [Documentation]     Mapping hàng hóa trên popup danh sách hàng liên kết
    [Arguments]     ${ma_Sku_sp_san}      ${ma_hh_KV}
    ${ChannelId}     get lazada channel id thr api     ${lazada_shop}
    ${get_item_id}    ${get_map_id}    Get id and item id in Lazada by item sku thr API    ${lazada_shop}    ${ma_Sku_sp_san}
    run keyword if     '${get_item_id}'=='0'    FAIL     check lại ${ma_Sku_sp_san}, có thể mã kiểm tra không tồn tại
    ${response}    API GET thông tin hàng hóa trên sàn Lazada      ${lazada_shop}    ${ma_Sku_sp_san}
    ${ten_sp_tren_san}    get value from json      ${response.json()}    $.Data..ItemName
    ${ItemId}    get value from json      ${response.json()}    $.Data..ItemId
    ${get_Parent_item_id}    get value from json      ${response.json()}    $.Data..ParentItemId
    ${get_Parent_item_id}  set variable if   ${get_Parent_item_id}   ${get_Parent_item_id}[0]   0
    ${ten_sp_tren_san}    set variable     ${ten_sp_tren_san}[0]
    ${ItemId}    set variable if     ${ItemId}      ${ItemId}[0]     0
    run keyword if       '${ItemId}'=='0'    Fail    Hàng hóa trên sàn có '${ma_Sku_sp_san}' không tồn tại
    ${retailerID}    get retailerid
    ${kv_pr_id}    get product id     ${ma_hh_KV}
    ${ten_hh_kv}    ${none}    get product name and price frm api     ${ma_hh_KV}
    ${body}    catenate    {"ChannelProduct":{"BasePrice":0,"Price":0,"OnHand":0,"OnOrder":0,"Reserved":0,"EditChannelUrl":"https://sellercenter.lazada.vn/product/publish/edit/${item_id}","Id":"${get_map_id}","ItemId":"${item_id}","ItemName":"${ten_sp_tren_san}","ItemSku":"${ma_Sku_sp_san}","ItemImages":[],"ParentItemId":"${get_Parent_item_id}","ChannelType":1,"Type":1,"RetailerId":${get_item_id},"RetailerCode":"${RETAILER_NAME}","BranchId":${branch_id},"ChannelId":${ChannelId},"IsConnected":false,"KvProductId":${kv_pr_id},"KvProductSku":"${ma_hh_KV}","ErrorMessage":"","Status":"active","ItemIdText":"ID: ${item_id}","ItemSkuText":"SKU: ${ma_Sku_sp_san}","platformProductUrl":"https://sellercenter.lazada.vn/product/publish/edit/${item_id}","kvProductUrl":"${web_url}Products?Code=","isLoading":false,"outputClass":"","KvProductFullName":"${ten_hh_kv}"}}
    log    ${body}
    ${headers}    Create Dictionary    branchid=${BRANCH_ID}       retailer=${RETAILER_NAME}           Authorization=${bearertoken}    content-type=application/json; charset=utf-8    accept=application/json
    Create Session    session1    ${CHANNEL_API}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /omnichannel/addproductandmapping    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${check}    API GET thông tin hàng hóa trên sàn Lazada      ${lazada_shop}    ${ma_Sku_sp_san}
    should contain     ${check.text}    "KvProductSku":"${ma_hh_kv}"

Xóa mapping HH Lazada bằng sản phẩm trên sàn
    [Documentation]     CHÚ Ý SAU kyeword này sẽ tắt tự động mapping hh, vì không tắt mapping hh không xóa được mapping hh nếu trừng SKU
    [Arguments]     ${input_shop_lzd}     ${ma_Sku_sp_san}
    Lấy thông tin cấu hình thiết lập                                lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                              lazada              auto_mapping_product=${False}
    ${get_channel_id}   get lazada channel id thr api      ${input_shop_lzd}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada    ${input_shop_lzd}    ${ma_Sku_sp_san}
    ${get_product_kv_id}    get value from json     ${resp.json()}    $.Data..KvProductId
    ${get_item_id}    get value from json     ${resp.json()}    $.Data..ItemId
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_product_kv_id}[0],"ChannelProductId":"${get_item_id}[0]"}
    Log    ${data_str}
    ${headers}=    Create Dictionary    branchid=${BRANCH_ID}       retailer=${RETAILER_NAME}     Authorization=${bearertoken}    Content-Type=application/json;    accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo     /omnichannel/deleteProductMapping   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada    ${input_shop_lzd}    ${ma_Sku_sp_san}
    should contain     ${resp.text}     "KvProductSku":""

Xóa mapping HH Lazada bằng sản phẩm trên sàn khi đang bật auto mapping
    [Arguments]     ${input_shop_lzd}     ${ma_Sku_sp_san}
    Lấy thông tin cấu hình thiết lập                                lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                              lazada              auto_mapping_product=${True}
    ${get_channel_id}   get lazada channel id thr api      ${input_shop_lzd}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada    ${input_shop_lzd}    ${ma_Sku_sp_san}
    ${get_product_kv_id}    get value from json     ${resp.json()}    $.Data..KvProductId
    ${get_item_id}    get value from json     ${resp.json()}    $.Data..ItemId
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_product_kv_id}[0],"ChannelProductId":"${get_item_id}[0]"}
    Log    ${data_str}
    ${headers}=    Create Dictionary    branchid=${BRANCH_ID}       retailer=${RETAILER_NAME}     Authorization=${bearertoken}    Content-Type=application/json;    accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo     /omnichannel/deleteProductMapping   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    400
    Lấy thông tin cấu hình thiết lập                                lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                              lazada              auto_mapping_product=${False}

Lấy thông tin tồn kho của sp trên sàn lazada
    [Arguments]    ${item_sku}
    ${resp1}    API GET thông tin hàng hóa trên sàn Lazada              ${lazada_shop}    ${item_sku}
    ${parent_item_id}    get value from json     ${resp1.json()}    $.Data..ParentItemId
    ${item_id}     get value from json     ${resp1.json()}     $.Data..ItemId
    ${response}     Get item information via Lazada api     ${parent_item_id}[0]   ${item_id}[0]
    log    ${response.json()['data']['skus'][0]['quantity']}
    ${ton_sp_san}    set variable     ${response.json()['data']['skus'][0]['quantity']}
    [Return]     ${ton_sp_san}

Xóa mapping HH Lazada bằng sản phẩm trên sàn khi đang bật auto mapping
    [Arguments]     ${input_shop_lzd}     ${ma_Sku_sp_san}
    Lấy thông tin cấu hình thiết lập                                lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                              lazada              auto_mapping_product=${True}
    ${get_channel_id}   get lazada channel id thr api      ${input_shop_lzd}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada    ${input_shop_lzd}    ${ma_Sku_sp_san}
    ${get_product_kv_id}    get value from json     ${resp.json()}    $.Data..KvProductId
    ${get_item_id}    get value from json     ${resp.json()}    $.Data..ItemId
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_product_kv_id}[0],"ChannelProductId":"${get_item_id}[0]"}
    Log    ${data_str}
    ${headers}=    Create Dictionary    branchid=${BRANCH_ID}       retailer=${RETAILER_NAME}     Authorization=${bearertoken}    Content-Type=application/json;    accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo     /omnichannel/deleteProductMapping   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    400
    [Return]     ${resp}
