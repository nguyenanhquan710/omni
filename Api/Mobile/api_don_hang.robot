*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource          api_dang_nhap.robot
Resource          api_khach_hang.robot
Resource          api_hang_hoa.robot
Resource          api_man_hinh_tong_quan.robot
*** Variables ***
${endpoint_create_order}                        /fp/invoices?v=1
${endpoint_tab_don_huy}                         /orders?canceledTabFilter=all&limit=20&page=1&platform=KvOrder%2CShopeeOrder%2CTiktokShopOrder%2CLazadaOrder&search=&sortBy=UpdatedAt&sortDirection=desc&tab=to-cancel
${endpoint_tab_da_giao}                         /orders?tab=shipped&page=1&limit=25&platform=ShopeeOrder%2CKvOrder&sortBy=UpdatedAt&sortDirection=desc&search=&canceledTabFilter=to-cancel
${endpoint_tab_dang_giao}                       /orders?tab=shipped&page=1&limit=25&platform=ShopeeOrder%2CKvOrder&sortBy=UpdatedAt&sortDirection=desc&search=&canceledTabFilter=to-cancel
${endpoint_tab_da_xu_ly}                        /orders?tab=processed&page=1&limit=25&platform=ShopeeOrder%2CKvOrder&sortBy=UpdatedAt&sortDirection=desc&search=&canceledTabFilter=to-cancel
${endpoint_tab_chua_xu_ly}                      /orders?tab=unprocessed&page=1&limit=25&platform=ShopeeOrder%2CKvOrder&sortBy=UpdatedAt&sortDirection=desc&search=&canceledTabFilter=to-cancel
${endpoint_create_order}                        /fp/invoices?v=1
${endpoint_payments}                            /fp/payments
${endpoint_kiotapi_orders_tabdagiao}            /orders?canceledTabFilter=to-cancel&limit=20&page=1&platform=KvOrder%2CShopeeOrder&sortBy=UpdatedAt&sortDirection=desc&tab=shipped

*** Keywords ***
Click hủy đơn hàng shopee tại tab chưa xử lý
    [Arguments]    ${ma_don_hang}    ${cancel_reason}=OUT_OF_STOCK    # hết hàng ${cancel_reason}=OUT_OF_STOCK, Khu vực không thể giao hàng ${cancel_reason}=UNDELIVERABLE_AREA
    ${resp}    Tìm kiếm đơn hàng theo tab    ${ma_don_hang}    unprocessed
    ${order_id}    set variable     ${resp.json()['OrderId']}
    ${item_id}    set variable     ${resp.json()['Items'][0]['item_id']}
    ${path}    set variable     /orders/${ma_don_hang}/cancel
    ${body}    set variable     { "cancelReason": "${cancel_reason}", "itemId": ${item_id}, "orderId": "${order_id}", "platform": "ShopeeOrder", "shopId": ${shopee_api_shop_id}, "variationId": 0 }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${endpoint_kvpos_oders}    headers=${headers}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request     session1    ${path}   # data=${body}
    log    ${response.text}
    should contain     ${response.text}     ${ma_don_hang}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Tìm kiếm đơn hàng theo tab
    [Documentation]     ${ten_tab} = unprocessed    (Chưa xử lý)         ${ten_tab} = shipping    (Đang giao)
        ...             ${ten_tab} = processed      (đã xử lý)           ${ten_tab} = shipped     (Đang giao)
    [Arguments]    ${ma_don_hang}    ${ten_tab}
    ${path}    set variable     /orders/${ma_don_hang}?tab=${ten_tab}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${endpoint_kvpos_oders}    headers=${headers}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request     session1    ${path}   # data=${body}
    log    ${response.text}
    should contain     ${response.text}     ${ma_don_hang}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Update lại số lượng sản phẩm, Bật giao hàng và click Hoàn thành đơn tại tab chưa xử lý
    [Arguments]    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}     ${so_luong_mua}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${tong_tien}    evaluate    ${gia_ban}*${so_luong_mua}
    ${ui_id}    generate random string     8    [LETTERS][NUMBERS]
    ${body}    catenate    {"Invoice":{"Description":"","PriceBookId":0,"OrderId":${id_don_hang},"TotalPaymentInvoice":${tong_tien},"FromFbPos":false,"SaleChannelId":0,"BranchId":${BranchId},"DeliveryDetail":{"SenderLocationId":0,"TotalPrice":300000,"Status":1,"Products":"[{\"name\":\"${ten_hh}\",\"quantity\":${so_luong_mua}}]","SenderAddress":"","Length":1,"OrderService":"","ContactNumber":"${sdt_kh}","Type":0,"Price":0,"SenderWardId":0,"DeliveryBy":${DeliveryBy},"Weight":500,"Height":1,"UseDefaultPartner":false,"Width":1,"SenderMobile":"${user_name}","UsingPriceCod":1,"Address":"fjsdal, Xã Bình Thạnh, An Giang - Huyện Châu Thành","Receiver":"${cus_inf}[2]"},"CustomerId":${cus_inf}[0],"SoldById":${SoldById},"PaymingAmount":0,"Discount":0,"UsingCod":1,"InvoiceDetails":[{"Quantity":${so_luong_mua},"ProductCode":"${ma_hh}","ProductId":${id_hh},"Discount":0,"Price":${gia_ban},"OrderDetailId":0],"TotalInvoice":${tong_tien},"Total":${tong_tien},"OrderCode":"${ma_don_hang}"}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/invoices      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${StatusValue}    get value from json      ${response.json()}    $.StatusValue
    Should Be Equal As Strings    ${StatusValue}    ['Đang xử lý']
    ${ma_hoa_don}    get value from json      ${response.json()}    $.Code
    ${id_hoa_don}    get value from json      ${response.json()}    $.Id
    ${ma_hoa_don}    set variable    ${ma_hoa_don}[0]
    ${id_hoa_don}    set variable    ${id_hoa_don}[0]
    [Return]    ${ma_hoa_don}    ${id_hoa_don}

Update lại số lượng sản phẩm, tắt giao hàng và click Hoàn thành đơn tại tab chưa xử lý
    [Arguments]    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}     ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}     ${so_luong_mua}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${ui_id}    generate random string     8    [LETTERS][NUMBERS]
    ${tong_tien}    evaluate    ${gia_ban}*${so_luong_mua}
    ${body}    set variable     {"Invoice":{"UsingCod":0,"Total":${tong_tien},"InvoiceDetails":[{"OrderDetailId":1002298013,"ProductCode":"${ma_hh}","Quantity":${so_luong_mua},"ProductId":${id_hh},"Price":${gia_ban},"Discount":0,"Uuid":"6a4b83b${ui_id}-0ec59347e40b"}],"TotalInvoice":${tong_tien},"CustomerId":${cus_inf}[0],"Discount":0,"SaleChannelId":0,"Payments":[{"Amount":${tong_tien},"Method":"Transfer","Id":-1}],"PriceBookId":0,"OrderCode":"${ma_don_hang}","Description":"","SoldById":${SoldById},"BranchId":${BranchId},"FromFbPos":false,"OrderId":${id_don_hang},"TotalPaymentInvoice":${tong_tien},"PaymingAmount":${tong_tien},"Uuid":"806ae305-4986${ui_id}2-97c31ea6e8b4"}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/invoices      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${StatusValue}    get value from json      ${response.json()}    $.StatusValue
    Should Be Equal As Strings    ${StatusValue}    ['Hoàn thành']
    ${ma_hoa_don}    get value from json      ${response.json()}    $.Code
    ${id_hoa_don}    get value from json      ${response.json()}    $.Id
    ${ma_hoa_don}    set variable    ${ma_hoa_don}[0]
    ${id_hoa_don}    set variable    ${id_hoa_don}[0]
    [Return]    ${ma_hoa_don}    ${id_hoa_don}

Tạo đơn hàng với KH xác định tại tab chưa xử lý
    [Arguments]    ${sdt_kh}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${ui_id}    generate random string     8    [LETTERS][NUMBERS]
    ${body}    set variable     {"Order":{"CustomerId":${cus_inf}[0],"FromFbPos":false,"Total":${gia_ban},"Discount":0,"Payments":[{"Method":"Transfer","Id":-1,"Amount":${gia_ban}}],"PriceBookId":0,"PaymingAmount":${gia_ban},"UsingCod":0,"BranchId":${BranchId},"Status":0,"TotalPaymentInvoice":${gia_ban},"Uuid":"ec2e8bc5${ui_id}8107b8734","SoldById":${SoldById},"TotalInvoice":${gia_ban},"OrderDetails":[{"OrderDetailId":0,"Discount":0,"Uuid":"aa70e15c-${ui_id}4a0ca582eb0","Price":${gia_ban},"ProductCode":"${ma_hh}","ProductId":${id_hh},"Quantity":1}],"SaleChannelId":0,"Extra":"{\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"},\\"Amount\\":${gia_ban},\\"PriceBookId\\":{\\"Name\\":\\"Bảng giá chung\\",\\"Id\\":0}}"}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/orders      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${StatusValue}    get value from json      ${response.json()}    $.StatusValue
    Should Be Equal As Strings    ${StatusValue}    ['Phiếu tạm']
    ${ma_don_hang}    get value from json      ${response.json()}    $.Code
    ${id_don_hang}    get value from json      ${response.json()}    $.Id
    ${ma_don_hang}    set variable    ${ma_don_hang}[0]
    ${id_don_hang}    set variable    ${id_don_hang}[0]
    [Return]    ${ma_don_hang}    ${id_don_hang}

Tạo đơn hàng khách KV thanh toán đã giao
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${CustomerId}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${ProductCode}", "ProductId": ${ProductId}, "Quantity": 1} ], "Payments": [ { "Amount": ${price}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${price}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${price}, "TotalInvoice": ${price}, "TotalPaymentInvoice": ${price}, "UsingCod": 0} }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    ${endpoint_create_order}      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${StatusValue}    get value from json      ${response.json()}    $.StatusValue
    Should Be Equal As Strings    ${StatusValue}    ['Hoàn thành']
    ${id_don_hang}    get value from json      ${response.json()}    $.Id
    ${id_don_hang}    set variable    ${id_don_hang}[0]
    set test variable       ${id_don_hang}     ${id_don_hang}
    [Return]    ${id_don_hang}

Tạo đơn hàng khách lẻ thanh toán đã giao
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${ProductCode}", "ProductId": ${ProductId}, "Quantity": 1} ], "Payments": [ { "Amount": ${price}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${price}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${price}, "TotalInvoice": ${price}, "TotalPaymentInvoice": ${price}, "UsingCod": 0} }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    ${endpoint_create_order}      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${StatusValue}    get value from json      ${response.json()}    $.StatusValue
    Should Be Equal As Strings    ${StatusValue}    ['Hoàn thành']
    ${id_don_hang}    get value from json      ${response.json()}    $.Id
    ${id_don_hang}    set variable    ${id_don_hang}[0]
    set test variable       ${id_don_hang}     ${id_don_hang}
    [Return]    ${id_don_hang}

Hủy đơn hàng vừa tạo
    [Arguments]     ${id_don_hang}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    delete request    session1    /fp/invoices/${id_don_hang}?IsVoidPayment=1
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo đơn hàng khách lẻ với sản phẩm vừa tạo
    [Arguments]     ${id_hh}    ${ma_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${ma_hh}", "ProductId": ${id_hh}, "Quantity": 1} ], "Payments": [ { "Amount": ${gia_ban}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${gia_ban}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 0} }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    ${endpoint_create_order}      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${StatusValue}    get value from json      ${response.json()}    $.StatusValue
    Should Be Equal As Strings    ${StatusValue}    ['Hoàn thành']
    ${id_don_hang}    get value from json      ${response.json()}    $.Id
    ${id_don_hang}    convert to string    ${id_don_hang}
    ${id_don_hang}    remove string    ${id_don_hang}   [       ]
    set test variable       ${id_don_hang}     ${id_don_hang}
    [Return]    ${id_don_hang}

Tạo đơn hàng khách KV với sản phẩm vừa tạo
    [Arguments]     ${id_hh}    ${ma_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${CustomerId}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${ma_hh}", "ProductId": ${id_hh}, "Quantity": 1} ], "Payments": [ { "Amount": ${gia_ban}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${gia_ban}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 0} }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    ${endpoint_create_order}      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${StatusValue}    get value from json      ${response.json()}    $.StatusValue
    Should Be Equal As Strings    ${StatusValue}    ['Hoàn thành']
    ${id_don_hang}    get value from json      ${response.json()}    $.Id
    ${id_don_hang}    convert to string    ${id_don_hang}
    ${id_don_hang}    remove string    ${id_don_hang}   [       ]
    set test variable       ${id_don_hang}     ${id_don_hang}
    [Return]    ${id_don_hang}

Lấy Danh sách đơn hàng tại tab đơn hủy
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_kiotapi}    headers=${headers}   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    ${endpoint_tab_don_huy}    headers=${headers}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${response}    convert to string    ${response.json()}
    ${DS_don}    create list
    ${DS_hoa_don}    get regexp matches      ${response}    HD\\d+
    ${length1}      get length    ${DS_hoa_don}
    log    ${DS_hoa_don}
    ${DS_don_hang}    get regexp matches      ${response}    DH\\d+
    ${length2}      get length    ${DS_don_hang}
    log    ${DS_don_hang}
    FOR    ${i}    IN RANGE    ${length1}
        append to list    ${DS_don}     ${DS_hoa_don}[${i}]
    END
    FOR    ${i}    IN RANGE    ${length2}
        append to list    ${DS_don}     ${DS_don_hang}[${i}]
    END
    log    ${DS_don}
    [Return]    ${DS_don}

Lấy Danh sách đơn hàng tại tab đã giao
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_kiotapi}    headers=${headers}   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    ${endpoint_tab_da_giao}    headers=${headers}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${response}    convert to string    ${response.json()}
    ${DS_hoa_don}    get regexp matches      ${response}    HD\\d+
    log    ${DS_hoa_don}
    [Return]    ${DS_hoa_don}

Lấy Danh sách đơn hàng tại tab đang giao
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_kiotapi}    headers=${headers}   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    ${endpoint_tab_dang_giao}    headers=${headers}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${response}    convert to string    ${response.json()}
    ${DS_hoa_don}    get regexp matches      ${response}    HD\\d+
    log    ${DS_hoa_don}
    [Return]    ${DS_hoa_don}

Lấy Danh sách đơn hàng tại tab đã xử lý
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_kiotapi}    headers=${headers}   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    ${endpoint_tab_da_xu_ly}    headers=${headers}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${response}    convert to string    ${response.json()}
    ${DS_hoa_don}    get regexp matches      ${response}    HD\\d+
    log    ${DS_hoa_don}
    [Return]    ${DS_hoa_don}

Lấy Danh sách đơn hàng tại tab chưa xử lý
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_kiotapi}    headers=${headers}   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    ${endpoint_tab_chua_xu_ly}    headers=${headers}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${response}    convert to string    ${response.json()}
    ${DS_don_hang}    get regexp matches      ${response}    DH\\d+
    log    ${DS_don_hang}
    [Return]    ${DS_don_hang}

Tạo đơn đặt hàng với Khách lẻ, tắt giao hàng
    [Documentation]
    [Arguments]     ${id_hh}    ${ma_hh}    ${ten_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    set variable   { "Order": { "BranchId": ${BranchId}, "Description": "", "Discount": 0, "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${ma_hh}", "ProductId": ${id_hh}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Status": 0, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 0 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json;
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/orders      data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${StatusValue}    get value from json      ${response.json()}    $.StatusValue
    Should Be Equal As Strings    ${StatusValue}    ['Phiếu tạm']
    ${ma_hoa_don}    get value from json      ${response.json()}    $.Code
    ${id_hoa_don}    get value from json      ${response.json()}    $.Id
    ${ma_hoa_don}    set variable    ${ma_hoa_don}[0]
    ${id_hoa_don}    set variable    ${id_hoa_don}[0]
    [Return]    ${ma_hoa_don}    ${id_hoa_don}

Hủy đơn hàng tại tab chưa xử lý
    [Arguments]     ${id_don_hang}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${ui_id}    generate random string      8    [LETTERS][NUMBERS]
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json;
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    delete request    session1    /fp/orders/${id_don_hang}?IsVoidPayment=true
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${response}    convert to string     ${response.json()}
    should contain    ${response}    Xóa dữ liệu thành công
    log to console      Xóa dữ liệu ${id_don_hang} thành công

Tạo đơn hàng khách KV có trạng thái 'đang giao' với sản phẩm vừa tạo
    [Arguments]     ${id_hh}    ${ma_hh}    ${gia_ban}      ${ten_hh}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}      set variable    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${CustomerId}, "DeliveryDetail": { "Address": "${Customer_address}", "ContactNumber": "${Customer_phone}", "DeliveryBy": ${DeliveryBy}, "Height": 1, "Length": 1, "OrderService": "", "Price": 0, "Products": "[{"name":"auto create hh ${ten_hh}","quantity":1}]", "Receiver": "${CustomerName}", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "${SenderMobile}", "SenderWardId": 0, "Status": 1, "TotalPrice": ${gia_ban}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 1, "Weight": 500, "Width": 1 }, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${ma_hh}", "ProductId": ${id_hh}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 1 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    ${endpoint_create_order}      data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${StatusValue}    get value from json      ${response.json()}    $.StatusValue
    Should Be Equal As Strings    ${StatusValue}    ['Đang xử lý']
    ${id_don_hang}    get value from json      ${response.json()}    $.Id
    ${id_don_hang}    convert to string    ${id_don_hang}
    ${id_don_hang}    remove string    ${id_don_hang}   [       ]
    set test variable       ${id_don_hang}     ${id_don_hang}
    [Return]    ${id_don_hang}

Tạo đơn hàng chưa thanh toán với khách hàng KV test công nợ
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${id_khach_hang_test_cong_no}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${ProductCode}", "ProductId": ${ProductId}, "Quantity": 1, } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${price}, "TotalInvoice": ${price}, "TotalPaymentInvoice": ${price}, "UsingCod": 0, } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    ${endpoint_create_order}      data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${InvoiceId}    get value from json    ${response.json()}       $.Id
    ${InvoiceId}    set variable    ${InvoiceId}[0]
    [Return]    ${InvoiceId}

Thanh toán công nợ
    [Arguments]    ${id_khach_hang}     ${InvoiceId}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    set variable     { "BranchId": ${BranchId}, "CustomerId": ${id_khach_hang}, "Method": "Cash", "Payments": [ { "Amount": ${price}, "InvoiceId": ${InvoiceId}, "UnPaid": ${price} } ] }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    ${endpoint_payments}         data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo đơn hàng chưa thanh toán có chọn khách hàng và bật giao hàng
    [Arguments]     ${sdt_kh}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${ui_id}    generate random string      8    [NUMBERS]
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${body_1}    catenate    {"Amount":0.0,"Complete":false,"MakeInvoice":false,"Order":{"BranchId":${BranchId},"BranchName":"","Code":"","Complete":false,"CreatedBy":1001325154,"CreatedDate":"","CustomerId":${cus_inf}[0],"CustomerName":"${cus_inf}[2]","DeliveryDetail":{"Address":"aaaaaa","AutoWeight":true,"BranchTakingAddressId":-1,"branchTakingAddressJson":"{\\"address\\":\\"\\",\\"branchId\\":1001211968,\\"check\\":false,\\"contactNumber\\":\\"84374656378\\",\\"createdBy\\":0,\\"createdDate\\":\\"\\",\\"default\\":false,\\"deliveryInfoes\\":[],\\"id\\":-1,\\"locationId\\":0,\\"locationName\\":\\"\\",\\"modifiedDate\\":\\"\\",\\"retailerId\\":0,\\"sTT\\":0,\\"wardId\\":0,\\"wardName\\":\\"\\"}","BranchTakingAddressStr":", ,  - 84374656378","ContactNumber":"${sdt_kh}","Coupon":"","DeliveryBy":${DeliveryBy},"Height":1,"isFirstChangeCod":false,"Length":1,"numExtraServiceTip":"","NumberOrderServiceAdds":[],"OriginalCod":0.0,"PartnerDeliverys":{"Code":"DT0001","Id":1001518991,"IsActive":true,"isDeleted":false,"LocationId":-1,"Name":"Đối tác mặc định","PartnerDeliveryGroupDetails":[],"TotalCodNeedPayment":0.0,"TotalCost":0.0,"TotalDebt":0.0,"TotalInvoiceCost":0.0,"TotalInvoicePayment":0.0,"TotalInvoiced":0.0,"TotalInvoices":0.0,"TotalWeight":0.0,"Type":0},"PartnerName":"","Price":0.0,"Products":"[{\\"name\\":\\"${ten_hh}\\",\\"quantity\\":1.0}]","Receiver":"${cus_inf}[2]","RequestWidgetJson":"","SenderAddress":"","SenderLocationId":0,"SenderMobile":"84374656378","SenderWardId":0,"Status":1,"TotalPrice":0.0,"Type":0,"TypeName":"","UseDefaultPartner":false,"UsingPriceCod":1,"Weight":500.0,"Width":1},"Description":"","Discount":0.0,"Extra":"{\\"Amount\\":0.0,\\"Method\\":{\\"Id\\":\\"Cash\\",\\"Label\\":\\"Tiền mặt\\"},\\"PriceBookId\\":{\\"ForAllCusGroup\\":false,\\"ForAllUser\\":false,\\"Id\\":-1,\\"IsActive\\":false,\\"isDeleted\\":false,\\"IsGlobal\\":false,\\"Name\\":\\"\\"}}","FromFbPos":false,"Id":-1,"InvoiceOrderSurcharges":[],"IsOffline":false,"OrderDetails":[{"BasePrice":${gia_ban},"CoConditionGiftPoint":false,"Discount":0.0,"Id":-1,"Note":"","OrderId":-1,"Price":${gia_ban},"ProductCode":"${ma_hh}","ProductId":${id_hh},"ProductName":"${ten_hh}","Quantity":1.0,"RetailerId":-1,"Uuid":""}],"PaidAmount":0.0,"PayingAmount":0.0,"Payments":[{"AccountId":1001111377,"Amount":0.0,"Id":-1,"Method":"Transfer"}],"Point":-1,"PurchaseDate":"","RetailerId":${RetailerId},"SaleChannelId":0,"SoldById":1001325154,"Status":0,"Statusvalue":"","SubTotal":0.0,"Surcharge":0.0,"Total":${gia_ban},"TotalBeforeDiscount":${gia_ban},"TotalPayment":0.0,"TotalQuantity":0.0,"UsingCod":1,"Uuid":"AndroidFBPOS561${ui_id}b-ad8e-3c6c6124"}}
    log    ${body_1}
    ${body_2}    catenate    {"Order":{"Total":${gia_ban},"PaymingAmount":0,"OrderDetails":[{"OrderDetailId":0,"Quantity":1,"Discount":0,"Price":${gia_ban},"ProductCode":"${ma_hh}","ProductId":${id_hh}],"UsingCod":1,"BranchId":${BranchId},"SaleChannelId":0,"SoldById":${SoldById},"PriceBookId":0,"Status":0,"FromFbPos":false,"TotalInvoice":${gia_ban},"DeliveryDetail":{"SenderLocationId":0,"UseDefaultPartner":false,"Type":0,"Status":1,"Address":"fjsdal, Xã Bình Thạnh, An Giang - Huyện Châu Thành","TotalPrice":${gia_ban},"SenderMobile":"${user_name}","DeliveryDetail":"[{\\"name\\":\\"${ten_hh}\\",\\"quantity\\":1}]","Receiver":"${cus_inf}[2]","UsingPriceCod":1,"ContactNumber":"${sdt_kh}","Length":1,"Weight":500,"OrderService":"","DeliveryBy":${DeliveryBy},"Height":1,"SenderAddress":"","SenderWardId":0,"Price":0,"Width":1},"Extra":"{\\"Amount\\":0,\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"}}","CustomerId":${cus_inf}[0],"Discount":0,"TotalPaymentInvoice":${gia_ban}}}
    log    ${body_2}
    ${body}    set variable if    '${env}'=='xteamauto01_app'    ${body_1}    ${body_2}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/orders?      data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${InvoiceId}    get value from json    ${response.json()}       $.Id
    ${ma_don_hang}    get value from json    ${response.json()}       $.Code
    ${InvoiceId}    set variable    ${InvoiceId}[0]
    ${ma_don_hang}    set variable    ${ma_don_hang}[0]
    [Return]    ${ma_don_hang}    ${InvoiceId}

Xử lý đơn tại tab chưa xử lý click hoàn thành thanh toán đơn chưa trả tiền
    [Arguments]    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${ui_id}    generate random string     8    [LETTERS][NUMBERS]
    ${body_1}     catenate    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${cus_inf}[0], "DeliveryDetail": { "Address": "aaaaaa", "ContactNumber": "0345213569", "DeliveryBy": ${DeliveryBy}, "Height": 1, "Length": 1, "OrderService": "", "Price": 0, "Products": "[{"name":"Auto Test So 1","quantity":1}]", "Receiver": "${cus_inf}[2]", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "84374656378", "SenderWardId": 0, "Status": 1, "TotalPrice": ${gia_ban}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 1, "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${ma_hh}", "ProductId": ${id_hh}, "Quantity": 1} ], "OrderCode": "${ma_don_hang}", "OrderId": ${id_don_hang}, "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001325154, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 1 } }
    log    ${body_1}
    ${body_2}    catenate    {"Invoice":{"UsingCod":1,"PaymingAmount":0,"Total":${gia_ban},"Description":"","TotalPaymentInvoice":${gia_ban},"BranchId":${BranchId},"SoldById":${SoldById},"OrderId":${id_don_hang},"PriceBookId":0,"FromFbPos":false,"InvoiceDetails":[{"OrderDetailId":1002298039,"Price":${gia_ban},"ProductId":${id_hh},"Quantity":1,"ProductCode":"${ma_hh}","Discount":0}],"SaleChannelId":0,"DeliveryDetail":{"SenderMobile":"${user_name}","ContactNumber":"${sdt_kh}","Price":0,"SenderLocationId":0,"Length":1,"Products":"[{\\"name\\":\\"${ten_hh}\\",\\"quantity\\":1}]","DeliveryBy":${DeliveryBy},"Address":"fjsdal, Xã Bình Thạnh, An Giang - Huyện Châu Thành","UsingPriceCod":1,"SenderAddress":"","Width":1,"Height":1,"UseDefaultPartner":false,"OrderService":"","Status":1,"Weight":500,"Type":0,"SenderWardId":0,"Receiver":"${cus_inf}[2]","TotalPrice":${gia_ban}},"CustomerId":${cus_inf}[0],"TotalInvoice":${gia_ban},"OrderCode":"${ma_don_hang}","Discount":0}}
    log    ${body_2}
    ${body}    set variable if    '${env}'=='xteamauto01_app'    ${body_1}    ${body_2}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/invoices?v=1      data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${StatusValue}    get value from json      ${response.json()}    $.StatusValue
    Should Be Equal As Strings    ${StatusValue}    ['Đang xử lý']
    ${ma_hoa_don}    get value from json      ${response.json()}    $.Code
    ${id_hoa_don}    get value from json      ${response.json()}    $.Id
    ${ma_hoa_don}    set variable    ${ma_hoa_don}[0]
    ${id_hoa_don}    set variable    ${id_hoa_don}[0]
    [Return]    ${ma_hoa_don}    ${id_hoa_don}

Xử lý đơn tại tab chưa xử lý click hoàn thành thanh toán đơn đã trả tiền
    [Arguments]    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${ui_id}    generate random string     8    [LETTERS][NUMBERS]
    ${body_1}     catenate    {"Invoice":{"addToAccount":"","BranchId":${BranchId},"CreatedBy":1001325154,"CreatedByGivenName":"Hoang Thi Sinh","CreatedDate":"","CustomerId":${cus_inf}[0],"DeliveryDetail":{"Address":"aaaaaa","AutoWeight":true,"BranchTakingAddressId":-1,"branchTakingAddressJson":"{\\"address\\":\\"\\",\\"branchId\\":${BranchId},\\"check\\":false,\\"contactNumber\\":\\"84374656378\\",\\"createdBy\\":0,\\"createdDate\\":\\"\\",\\"default\\":false,\\"deliveryInfoes\\":[],\\"id\\":-1,\\"locationId\\":0,\\"locationName\\":\\"\\",\\"modifiedDate\\":\\"\\",\\"retailerId\\":0,\\"sTT\\":0,\\"wardId\\":0,\\"wardName\\":\\"\\"}","BranchTakingAddressStr":", ,  - 84374656378","ContactNumber":"${sdt_kh}","Coupon":"","DeliveryBy":${DeliveryBy},"Height":1,"isFirstChangeCod":false,"Length":1,"LocationId":7,"LocationName":"An Giang - Huyện An Phú","numExtraServiceTip":"","NumberOrderServiceAdds":[],"OriginalCod":0.0,"PartnerDeliverys":{"Code":"DT0001","Id":1001518991,"IsActive":true,"isDeleted":false,"LocationId":-1,"Name":"Đối tác mặc định","PartnerDeliveryGroupDetails":[],"TotalCodNeedPayment":0.0,"TotalCost":0.0,"TotalDebt":0.0,"TotalInvoiceCost":0.0,"TotalInvoicePayment":0.0,"TotalInvoiced":0.0,"TotalInvoices":0.0,"TotalWeight":0.0,"Type":0},"PartnerName":"","Price":0.0,"Products":"[{\\"name\\":\\"${ten_hh}\\",\\"quantity\\":1.0}]","Receiver":"${cus_inf}[2]","RequestWidgetJson":"","SenderAddress":"","SenderLocationId":0,"SenderMobile":"84374656378","SenderWardId":0,"Status":1,"TotalPrice":0.0,"Type":0,"TypeName":"","UseDefaultPartner":false,"UsingPriceCod":1,"WardId":10447,"WardName":"Thị trấn An Phú","Weight":500.0,"Width":1},"Description":"","Discount":0.0,"FromFbPos":false,"Id":-1,"InvoiceDetails":[{"BasePrice":${gia_ban},"Discount":0.0,"IsLotSerialControl":false,"IsRewardPoint":false,"Note":"","OrderDetailId":1002297710,"Price":${gia_ban},"ProductCode":"${ma_hh}","ProductId":${id_hh},"ProductName":"${ten_hh}","Quantity":1.0,"Unit":"","Uuid":"AndroidFBPOS1fa31724-2df5-41c3-8133-da858d898811"}],"InvoiceOrderSurcharges":[],"OrderCode":"${ma_don_hang}","OrderId":${id_don_hang},"PayingAmount":0.0,"Payments":[{"AccountId":1001111377,"Amount":0.0,"Id":-1,"Method":"Transfer"}],"RetailerId":${RetailerId},"SaleChannelId":0,"SoldById":1001325154,"SubTotal":0.0,"Surcharge":0.0,"Total":${gia_ban},"TotalBeforeDiscount":${gia_ban},"Type":1,"UsingCod":1,"Uuid":"AndroidFBPOSa74a9${ui_id}9b5e33335aba"}}
    log    ${body_1}
    ${body_2}    catenate    {"Invoice":{"PriceBookId":0,"FromFbPos":false,"OrderCode":"${ma_don_hang}","TotalPaymentInvoice":0,"DeliveryDetail":{"Products":"[{\"name\":\"${ten_hh}\",\"quantity\":1}]","SenderMobile":"${user_name}","SenderLocationId":0,"SenderWardId":0,"Type":0,"Receiver":"${cus_inf}[2]","UseDefaultPartner":false,"Address":"${Customer_address}","UsingPriceCod":1,"Width":1,"OrderService":"","TotalPrice":${gia_ban},"ContactNumber":"${sdt_kh}","Status":1,"Price":0,"Length":1,"SenderAddress":"","Height":1,"Weight":500,"DeliveryBy":${DeliveryBy}},"InvoiceDetails":[{"Uuid":"9ec0a23a${ui_id}902bb3f7c18f","OrderDetailId":1002298045,"ProductCode":"${ma_hh}","ProductId":${id_hh},"Quantity":1,"Discount":0,"Price":${gia_ban}}],"OrderId":${id_don_hang},"SoldById":${SoldById},"Discount":0,"TotalInvoice":0,"SaleChannelId":0,"CustomerId":${cus_inf}[0],"UsingCod":1,"Description":"","Total":0,"PaymingAmount":0,"BranchId":${BranchId}}}
    log    ${body_2}
    ${body}    set variable if    '${env}'=='xteamauto01_app'    ${body_1}    ${body_2}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/invoices      data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${StatusValue}    get value from json      ${response.json()}    $.StatusValue
    Should Be Equal As Strings    ${StatusValue}    ['Đang xử lý']
    ${ma_hoa_don}    get value from json      ${response.json()}    $.Code
    ${id_hoa_don}    get value from json      ${response.json()}    $.Id
    ${ma_hoa_don}    set variable    ${ma_hoa_don}[0]
    ${id_hoa_don}    set variable    ${id_hoa_don}[0]
    [Return]    ${ma_hoa_don}    ${id_hoa_don}

Click hoàn thành và thu tiền hóa đơn tại tab đã xử lý
    [Arguments]    ${sdt_kh}    ${InvoiceId}    ${gia_ban}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${body}     catenate    {"branchId":${BranchId},"CustomerId":${cus_inf}[0],"Method":"Cash","Payments":[{"Amount":${gia_ban},"InvoiceId":${InvoiceId},"UnPaid":${gia_ban}}]}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/payments      data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    Create Session    session2    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1   /fp/invoices/${InvoiceId}/changeStatusDelivery?Status=3
    should contain    ${response.text}    Success

Tạo đơn hàng đã thanh toán có giao hàng và KH xác định
    [Arguments]    ${sdt_kh}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${ui_id}    generate random string      8    [NUMBERS]
    ${body_1}    catenate    {"Amount":0.0,"Complete":false,"MakeInvoice":false,"Order":{"BranchId":${BranchId},"BranchName":"","Code":"","Complete":false,"CreatedBy":1001325154,"CreatedDate":"","CustomerId":${cus_inf}[0],"CustomerName":"${cus_inf}[2]","DeliveryDetail":{"Address":"aaaaaa","AutoWeight":true,"BranchTakingAddressId":-1,"branchTakingAddressJson":"{\\"address\\":\\"\\",\\"branchId\\":${BranchId},\\"check\\":false,\\"contactNumber\\":\\"${user_name}\\",\\"createdBy\\":0,\\"createdDate\\":\\"\\",\\"default\\":false,\\"deliveryInfoes\\":[],\\"id\\":-1,\\"locationId\\":0,\\"locationName\\":\\"\\",\\"modifiedDate\\":\\"\\",\\"retailerId\\":0,\\"sTT\\":0,\\"wardId\\":0,\\"wardName\\":\\"\\"}","BranchTakingAddressStr":", ,  - ${user_name}","ContactNumber":"${sdt_kh}","Coupon":"","DeliveryBy":${DeliveryBy},"Height":1,"isFirstChangeCod":false,"Length":1,"numExtraServiceTip":"","NumberOrderServiceAdds":[],"OriginalCod":0.0,"PartnerDeliverys":{"Code":"DT0001","Id":1001518991,"IsActive":true,"isDeleted":false,"LocationId":-1,"Name":"Đối tác mặc định","PartnerDeliveryGroupDetails":[],"TotalCodNeedPayment":0.0,"TotalCost":0.0,"TotalDebt":0.0,"TotalInvoiceCost":0.0,"TotalInvoicePayment":0.0,"TotalInvoiced":0.0,"TotalInvoices":0.0,"TotalWeight":0.0,"Type":0},"PartnerName":"","Price":0.0,"Products":"[{\\"name\\":\\"Sp Test Auto 6\\",\\"quantity\\":1.0}]","Receiver":"${cus_inf}[2]o","RequestWidgetJson":"","SenderAddress":"","SenderLocationId":0,"SenderMobile":"${user_name}","SenderWardId":0,"Status":1,"TotalPrice":0.0,"Type":0,"TypeName":"","UseDefaultPartner":false,"UsingPriceCod":1,"Weight":500.0,"Width":1},"Description":"","Discount":0.0,"Extra":"{\\"Amount\\":0.0,\\"Method\\":{\\"Id\\":\\"Cash\\",\\"Label\\":\\"Tiền mặt\\"},\\"PriceBookId\\":{\\"ForAllCusGroup\\":false,\\"ForAllUser\\":false,\\"Id\\":-1,\\"IsActive\\":false,\\"isDeleted\\":false,\\"IsGlobal\\":false,\\"Name\\":\\"\\"}}","FromFbPos":false,"Id":-1,"InvoiceOrderSurcharges":[],"IsOffline":false,"OrderDetails":[{"BasePrice":${gia_ban},"CoConditionGiftPoint":false,"Discount":0.0,"Id":-1,"Note":"","OrderId":-1,"Price":${gia_ban},"ProductCode":"${ma_hh}","ProductId":${id_hh},"ProductName":"${ten_hh}","Quantity":1.0,"RetailerId":-1,"Uuid":""}],"PaidAmount":0.0,"PayingAmount":${gia_ban},"Payments":[{"AccountId":1001111377,"Amount":${gia_ban},"Id":-1,"Method":"Transfer"}],"Point":-1,"PurchaseDate":"","RetailerId":${RetailerId},"SaleChannelId":0,"SoldById":1001325154,"Status":0,"Statusvalue":"","SubTotal":0.0,"Surcharge":0.0,"Total":${gia_ban},"TotalBeforeDiscount":${gia_ban},"TotalPayment":0.0,"TotalQuantity":0.0,"UsingCod":1,"Uuid":"AndroidFBPOS427565e${ui_id}6f04e8f150a1"}}
    log    ${body_1}
    ${body_2}    catenate    {"Order":{"FromFbPos":false,"Payments":[{"Method":"Transfer","Amount":${gia_ban},"Id":-1}],"Discount":0,"Total":${gia_ban},"BranchId":${BranchId},"PaymingAmount":${gia_ban},"DeliveryDetail":{"OrderService":"","UseDefaultPartner":false,"Address":"${Customer_address}","TotalPrice":${gia_ban},"Height":1,"ContactNumber":"${sdt_kh}","SenderMobile":"${user_name}","Width":1,"UsingPriceCod":1,"SenderAddress":"","DeliveryBy":${DeliveryBy},"Length":1,"SenderLocationId":0,"DeliveryDetail":"[{\\"name\\":\\"${ten_hh}\\",\\"quantity\\":1}]","Weight":500,"Type":0,"SenderWardId":0,"Status":1,"Price":0,"Receiver":"${cus_inf}[2]"},"TotalInvoice":${gia_ban},"Extra":"{\\"Amount\\":${gia_ban},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"}}","Status":0,"UsingCod":1,"PriceBookId":0,"CustomerId":${cus_inf}[0],"OrderDetails":[{"Uuid":"40d368b3-8${ui_id}c07b0e4","Price":${gia_ban},"ProductId":${id_hh},"Quantity":1,"Discount":0,"OrderDetailId":0,"ProductCode":"${ma_hh}"}],"TotalPaymentInvoice":${gia_ban},"SoldById":${SoldById},"SaleChannelId":0}}
    log    ${body_2}
    ${body}    set variable if    '${env}'=='xteamauto01_app'    ${body_1}    ${body_2}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/orders?      data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Click hoàn thành với đơn đã trả tiền tại tab Đã xử lý
    [Arguments]    ${InvoiceId}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session2    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1   /fp/invoices/${InvoiceId}/changeStatusDelivery?Status=3
    Should Be Equal As Strings    ${response.status_code}    200
    should contain    ${response.text}    Success

Tạo đơn hàng khách lẻ chưa thu tiền ở trạng thái đang giao
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "DeliveryDetail": { "Address": "", "ContactNumber": "", "DeliveryBy": ${DeliveryBy}, "Height": 1, "Length": 1, "OrderService": "", "Price": 0, "Products": "[{"name":"${Product_name}","quantity":1}]", "Receiver": "", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "${SenderMobile}", "SenderWardId": 0, "Status": 1, "TotalPrice": ${price} , "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 1, "Weight": 500, "Width": 1 }, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${ProductCode}", "ProductId": ${ProductId}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${price}, "TotalInvoice": ${price}, "TotalPaymentInvoice": ${price}, "UsingCod": 1 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    ${endpoint_create_order}         data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${InvoiceId}    get value from json    ${response.json()}       $.Id
    ${InvoiceId}    set variable    ${InvoiceId}[0]
    ${Code}         get value from json    ${response.json()}       $.Code
    ${Code}         set variable    ${Code}[0]
    [Return]    ${InvoiceId}        ${Code}

Click button hoàn thành để chuyển đơn hàng sang tab Đã giao với trạng thái 'giao thành công'
    [Arguments]    ${InvoiceId}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/invoices/${InvoiceId}/changeStatusDelivery?Status=3
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Get thông tin đơn hàng đầu tiên trong tab Đã giao
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_kiotapi}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    ${endpoint_kiotapi_orders_tabdagiao}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${orderId}      get value from json    ${response.json()}       $.orders[:1].OrderId
    ${orderId}      set variable    ${orderId}[0]
    ${orderStatus}  get value from json    ${response.json()}       $.orders[:1].Status
    ${orderStatus}  set variable    ${orderStatus}[0]
    ${TotalPrice}   get value from json    ${response.json()}       $.orders[:1].TotalPrice
    ${TotalPrice}   set variable    ${TotalPrice}[0]
    [Return]    ${orderId}      ${orderStatus}      ${TotalPrice}

Get thông tin hóa đơn theo mã đơn hàng
    [Arguments]    ${id_don_hang}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    /fp/invoices/${id_don_hang}?Includes=Customer%2CInvoiceDetails
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${Delivery}     get value from json     ${response.json()}    $.InvoiceDelivery.ServiceCodeText
    ${Delivery}     set variable    ${Delivery}[0]
    ${TotalPrice}   get value from json    ${response.json()}       $.Total
    ${TotalPrice}   set variable    ${TotalPrice}[0]
    ${Discount}     get value from json    ${response.json()}       $.Discount
    ${Discount}     set variable    ${Discount}[0]
    ${khach_can_tra}     get value from json    ${response.json()}       $.SubTotal
    ${khach_can_tra}     set variable    ${khach_can_tra}[0]
    ${khach_da_tra}     get value from json    ${response.json()}       $.Surcharge
    ${khach_da_tra}     set variable    ${khach_da_tra}[0]
    ${CreatedDate}     get value from json    ${response.json()}       $.CreatedDate
    ${CreatedDate}     set variable    ${CreatedDate}[0]
    [Return]    ${Delivery}      ${TotalPrice}      ${Discount}     ${khach_can_tra}    ${khach_da_tra}     ${CreatedDate}

Hủy hóa đơn theo mã đơn hàng
    [Arguments]    ${id_don_hang}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    delete request    session1    /fp/invoices/${id_don_hang}?IsVoidPayment=1
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}    Xóa dữ liệu thành công
    log to console      Xóa hóa đơn có id "${id_don_hang}" thành công

Tạo hóa đơn thường với hai hàng hóa Kv có KH và bật giao hàng
    [Arguments]     ${sdt_kh}    ${id_hh_1}    ${ma_hh_1}    ${gia_ban_1}      ${ten_hh_1}    ${id_hh_2}     ${ma_hh_2}    ${gia_ban_2}    ${ten_hh_2}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${gia_ban_1}    convert to number    ${gia_ban_1}
    ${gia_ban_2}    convert to number    ${gia_ban_2}
    ${tong_tien}    evaluate     ${gia_ban_1}+${gia_ban_2}
    ${ui_id}    generate random string      8    [NUMBERS]
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${body_1}    catenate      {"Invoice":{"Discount":0,"UsingCod":1,"TotalInvoice":${tong_tien},"CustomerId":${cus_inf}[0],"DeliveryDetail":{"Price":0,"DeliveryBy":${DeliveryBy},"SenderAddress":"","OrderService":"","Status":1,"SenderMobile":"${user_name}","SenderWardId":0,"Address":"1A - Yết Kiêu, Phường Trần Hưng Đạo, Hà Nội - Quận Hoàn Kiếm","Weight":500,"Height":1,"ContactNumber":"${sdt_kh}","TotalPrice":${tong_tien},"UsingPriceCod":1,"SenderLocationId":0,"Type":0,"UseDefaultPartner":false,"Products":"[{\\"name\\":\\"${ten_hh_1}\\",\\"quantity\\":1},{\\"name\\":\\"${ten_hh_2}\\",\\"quantity\\":1}]","Length":1,"Width":1,"Receiver":"Roice"},"InvoiceDetails":[{"ProductId":${id_hh_1},"Uuid":"d553de6f-1${ui_id}459ed2b6","ProductCode":"${ma_hh_1}","Price":${gia_ban_1},"Discount":0,"OrderDetailId":0,"Quantity":1},{"Uuid":"bf6edc7e-4418-4d7b-9504-26703e606940","ProductCode":"${ma_hh_2}","Price":${gia_ban_2},"Discount":0,"OrderDetailId":0,"ProductId":${id_hh_2},"Quantity":1}],"BranchId":${BranchId},"SoldById":${SoldById},"Total":${tong_tien},"TotalPaymentInvoice":${tong_tien},"FromFbPos":false,"Uuid":"085488d2-7288-49${ui_id}05589e8d","SaleChannelId":0,"PriceBookId":0,"PaymingAmount":0}}
    log    ${body_1}
    ${body_2}    catenate     {"Invoice":{"TotalInvoice":${tong_tien},"BranchId":${BranchId},"DeliveryDetail":{"UseDefaultPartner":false,"SenderAddress":"","Products":"[{\"name\":\"${ten_hh_2}\",\"quantity\":1},{\"name\":\"${ten_hh_1}\",\"quantity\":1}]","Price":0,"Receiver":"${cus_inf}[2]","TotalPrice":${tong_tien},"Address":"1A Yết Kiêu, Phường Trần Hưng Đạo, Hà Nội - Quận Hoàn Kiếm","UsingPriceCod":1,"DeliveryBy":${DeliveryBy},"Width":1,"Length":1,"Weight":500,"SenderMobile":"${SenderMobile}","ContactNumber":"${sdt_kh}","Type":0,"Height":1,"SenderLocationId":0,"SenderWardId":0,"OrderService":"","Status":1},"InvoiceDetails":[{"ProductCode":"${ma_hh_2}","Quantity":1,"OrderDetailId":0,"ProductId":${id_hh_2},"Price":${gia_ban_2},"Uuid":"a4c2d2a${ui_id}dfa","Discount":0},{"Price":${gia_ban_1},"Discount":0,"Uuid":"24692a57-a797${ui_id}e19deba","ProductCode":"${ma_hh_1}","Quantity":1,"OrderDetailId":0,"ProductId":${id_hh_1}}],"CustomerId":${cus_inf}[0],"SaleChannelId":0,"FromFbPos":false,"PaymingAmount":0,"Uuid":"1469b30${ui_id}-1ae1fe30436c","PriceBookId":0,"UsingCod":1,"SoldById":${SoldById},"TotalPaymentInvoice":${tong_tien},"Total":${tong_tien},"Discount":0}}
    log    ${body_2}
    ${body}    set variable if    '${env}'=='xteamauto01_app'    ${body_1}    ${body_2}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /fp/invoices?v=1      data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${InvoiceId}    get value from json    ${response.json()}       $.Id
    ${ma_don_hang}    get value from json    ${response.json()}       $.Code
    ${InvoiceId}    set variable    ${InvoiceId}[0]
    ${ma_don_hang}    set variable    ${ma_don_hang}[0]
    [Return]    ${ma_don_hang}    ${InvoiceId}

Tạo đơn đặt hàng theo id hàng hóa
    [Arguments]    ${product_id}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    Catenate   { "Order": { "BranchId": ${BranchId}, "Description": "", "Discount": 0, "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": 0, "ProductCode": "None", "ProductId": ${product_id}, "Quantity": 3, "Uuid": "cf4116c6-7311-4203-b3ec-3dcf28a3a043" } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 0, "Uuid": "c35b3cb7-c04c-4e4c-aa93-206ebf7aca23" } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Tạo đơn đặt hàng theo id hàng hóa khi vượt tồn kho
    [Arguments]    ${product_id}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    Catenate   { "Order": { "BranchId": ${BranchId}, "Description": "", "Discount": 0, "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": 0, "ProductCode": "None", "ProductId": ${product_id}, "Quantity": 3, "Uuid": "cf4116c6-7311-4203-b3ec-3dcf28a3a043" } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 0, "Uuid": "c35b3cb7-c04c-4e4c-aa93-206ebf7aca23" } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    [Return]    ${response}

Tạo đơn đặt hàng có số lượng bán là số thập phân
    [Documentation]    ${so_luong} số thập phân dùng dấu chấm, ví dụ 1.5
    [Arguments]    ${product_id}    ${so_luong}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${product_code}     Get thông tin hàng hóa trên app           ${product_id}
    ${total_price}      evaluate    ${gia_ban}*${so_luong}
    ${body}    Catenate   { "Order": { "BranchId": ${BranchId}, "Description": "", "Discount": 0, "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${product_id}, "Quantity": ${so_luong} } ], "Payments": [ { "Amount": ${total_price}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${total_price}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": ${total_price}, "TotalInvoice": ${total_price}, "TotalPaymentInvoice": ${total_price}, "UsingCod": 0 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo đơn đặt hàng có 2 hàng hóa
    [Arguments]    ${ten_hang_hoa_1}        ${ten_hang_hoa_2}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${product_id_1}     Get ID hàng hóa theo tên hàng hóa       ${ten_hang_hoa_1}
    ${product_code_1}   Get thông tin hàng hóa trên app         ${product_id_1}
    ${product_id_2}     Get ID hàng hóa theo tên hàng hóa       ${ten_hang_hoa_2}
    ${product_code_2}   Get thông tin hàng hóa trên app         ${product_id_2}
    ${body}    Catenate    { "Order": { "BranchId": ${BranchId}, "Description": "", "Discount": 0, "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": 0, "ProductCode": "${product_code_1}", "ProductId": ${product_id_1}, "Quantity": 1 }, { "Discount": 0, "OrderDetailId": 0, "Price": 0, "ProductCode": "${product_code_2}", "ProductId": ${product_id_2}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 0 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Tạo đơn đặt hàng khách lẻ có 2 hàng hóa đã thanh toán
    [Arguments]    ${ten_hang_hoa_1}        ${ten_hang_hoa_2}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${product_id_1}     Get ID hàng hóa theo tên hàng hóa       ${ten_hang_hoa_1}
    ${product_code_1}   Get thông tin hàng hóa trên app         ${product_id_1}
    ${gia_sp_1}     set variable    ${gia_ban}
    ${product_id_2}     Get ID hàng hóa theo tên hàng hóa       ${ten_hang_hoa_2}
    ${product_code_2}   Get thông tin hàng hóa trên app         ${product_id_2}
    ${gia_sp_2}     set variable    ${gia_ban}
    ${Amount}       evaluate    ${gia_sp_1}+${gia_sp_2}
    ${body}     catenate    { "Order": { "BranchId": ${BranchId}, "Description": "", "Discount": 0, "Extra": "{\\"Amount\\":${Amount},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"}}", "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_sp_2}, "ProductCode": "${product_code_2}", "ProductId": ${product_id_2}, "Quantity": 1 }, { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_sp_1}, "ProductCode": "${product_code_1}", "ProductId": ${product_id_1}, "Quantity": 1 } ], "Payments": [ { "Amount": ${Amount}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${Amount}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": ${Amount}, "TotalInvoice": ${Amount}, "TotalPaymentInvoice": ${Amount}, "UsingCod": 0 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Tạo đơn đặt hàng theo id hàng hóa và id khách hàng
    [Arguments]     ${product_id}    ${customer_id}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${body}    Catenate   { "Order": { "BranchId": ${BranchId}, "CustomerId": ${customer_id}, "Description": "", "Discount": 0, "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": 0, "ProductCode": "None", "ProductId": ${product_id}, "Quantity": 3, "Uuid": "cf4116c6-7311-4203-b3ec-3dcf28a3a043" } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 0, "Uuid": "c35b3cb7-c04c-4e4c-aa93-206ebf7aca23" } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Tạo đơn đặt hàng khách lẻ có bật giao hàng theo id hàng hóa
    [Arguments]     ${product_id}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${product_code}    Get thông tin hàng hóa trên app         ${product_id}
    ${body}     catenate    { "Order": { "BranchId": ${BranchId}, "DeliveryDetail": { "Address": "", "ContactNumber": "", "DeliveryBy": 1001518731, "Height": 1, "Length": 1, "Price": 0, "Receiver": "Khách lẻ", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "+84902197710", "SenderWardId": 0, "Status": 1, "TotalPrice": 0, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 0, "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": 0, "ProductCode": "${product_code}", "ProductId":  ${product_id}, "Quantity": 1 } ], "PaymingAmount": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 1 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo đơn đặt hàng có bật giao hàng theo tên hàng hóa và id khách hàng
    [Arguments]     ${product_name}    ${sdt_kh}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_id}    Get ID Khách hàng theo số điện thoại Kh     ${sdt_kh}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
#    ${body}     catenate    { "Order": { "BranchId": ${BranchId}, "CustomerId": ${cus_id}[0], "DeliveryDetail": { "Address": "", "DeliveryBy": 1001518731, "DeliveryDetail": "[{\\"name\\":\\"${product_name}\\",\\"quantity\\":1}]", "Height": 1, "Length": 1, "Price": 0, "Receiver": "", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "+84902197710", "SenderWardId": 0, "Status": 1, "TotalPrice": ${gia_ban}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 0, "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "Extra": "{\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Amount\\":${gia_ban},\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"}}", "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "PaymingAmount": ${gia_ban}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 1 } }
    ${body}     catenate    { "Order": { "BranchId": ${BranchId}, "CustomerId": ${cus_id}[0], "DeliveryDetail": { "Address": "", "DeliveryBy": 1001518731, "DeliveryDetail": "[{\\"name\\":\\"${product_name}\\",\\"quantity\\":1}]", "Height": 1, "Length": 1, "Price": 0, "Receiver": "", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "+84902197710", "SenderWardId": 0, "Status": 1, "TotalPrice": ${gia_ban}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 0, "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "Extra": "{\\"PriceBookId\\":{\\"Name\\":\\"Bảng giá chung\\",\\"Id\\":0},\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"},\\"Amount\\":${gia_ban}}", "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "Payments": [ { "Amount": ${gia_ban}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${gia_ban}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 1 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Tạo đơn đặt hàng có bật giao hàng theo tên hàng hóa và id khách hàng - nhập thông tin giao hàng
    [Arguments]     ${product_name}    ${sdt_kh}    ${ten_kh}    ${dia_chi}=auto    ${phuong}=auto
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_id}    Get ID Khách hàng theo số điện thoại Kh     ${sdt_kh}
    ${cus_id}       set variable    ${cus_id}[0]
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${dia_chi}    run keyword if     '${dia_chi}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${dia_chi}      catenate    Phố ${dia_chi}
    ${phuong}     run keyword if     '${phuong}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${phuong}       catenate    Phường ${phuong}
    ${body}     catenate    { "Order": { "BranchId": ${BranchId}, "CustomerId": ${cus_id}, "DeliveryDetail": { "Address": "${dia_chi}", "ContactNumber": "0123456789", "DeliveryBy": 1001518731, "DeliveryDetail": "[{\\"name\\":\\"${product_name}\\",\\"quantity\\":1}]", "Height": 1, "Length": 1, "LocationId": 242, "Price": 0, "Receiver": "${ten_kh}", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "+84902197710", "SenderWardId": 0, "Status": 1, "TotalPrice": 0, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 0, "WardName": "${phuong}", "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "Extra": "{\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Amount\\":0}", "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": 0, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 1 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Tạo đơn đặt hàng có phương thức thanh toán = Thu tiền khi nhận hàng (COD)
    [Arguments]     ${product_name}    ${sdt_kh}    ${ten_kh}    ${dia_chi}=auto    ${phuong}=auto
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_id}    Get ID Khách hàng theo số điện thoại Kh     ${sdt_kh}
    ${cus_id}       set variable    ${cus_id}[0]
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${dia_chi}    run keyword if     '${dia_chi}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${dia_chi}      catenate    Phố ${dia_chi}
    ${phuong}     run keyword if     '${phuong}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${phuong}       catenate    Phường ${phuong}
    ${body}     catenate    { "Order": { "BranchId": ${BranchId}, "CustomerId": ${cus_id}, "DeliveryDetail": { "Address": "${dia_chi}", "ContactNumber": "${sdt_kh}", "DeliveryBy": 1001518731, "DeliveryDetail": "[{\\"name\\":\\"${product_name}\\",\\"quantity\\":1}]", "Height": 1, "Length": 1, "LocationId": 242, "Price": 0, "Receiver": "${ten_kh}", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "+84902197710", "SenderWardId": 0, "Status": 1, "TotalPrice": ${gia_ban}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 1, "WardName": "${phuong}", "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "Extra": "{\\"Method\\":{\\"Id\\":\\"cod\\",\\"Label\\":\\"cod\\"},\\"Amount\\":0,\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"}}", "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": 0, "UsingCod": 1 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo đơn đặt hàng theo tên hàng hóa và tiền khách thanh toán
    [Arguments]     ${product_name}        ${tien_khach_thanh_toan}     ${sdt_kh}=null
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${body}     catenate    { "Order": { "BranchId": ${BranchId}, "Description": "", "Discount": 0, "Extra": "{\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Amount\\":${tien_khach_thanh_toan}}", "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "Payments": [ { "Amount": ${gia_ban}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${gia_ban}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 0 } }
    IF    '${sdt_kh}'!='null'
            ${cus_id}    Get ID Khách hàng theo số điện thoại Kh     ${sdt_kh}
            ${cus_id}       set variable    ${cus_id}[0]
            ${body}     catenate    { "Order": { "BranchId": ${BranchId}, "CustomerId": ${cus_id}, "Description": "", "Discount": 0, "Extra": "{\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"},\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Amount\\":${tien_khach_thanh_toan}}", "FromFbPos": false, "OrderDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "Payments": [ { "Amount": ${gia_ban}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${gia_ban}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Status": 0, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 0 } }
    END
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo đơn hàng thanh toán theo tên hàng hóa
    [Arguments]    ${product_name}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": 0, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 0 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo đơn hàng thanh toán có bật giao hàng theo tên hàng hóa và id khách hàng
    [Arguments]     ${product_name}    ${sdt_kh}    ${ten_kh}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${cus_inf}        Get thông tin KH theo số điện thoại       ${sdt_kh}
    ${cus_id}     set variable    ${cus_inf}[0]
    ${dia_chi}    set variable    ${cus_inf}[3]
    ${phuong}     set variable    ${cus_inf}[4]
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${cus_id}, "DeliveryDetail": { "Address": "${dia_chi}", "ContactNumber": "${sdt_kh}", "DeliveryBy": 1001518731, "Height": 1, "Length": 1, "LocationId": 242, "Price": 0, "Products": "[{\\"name\\":\\"${product_name}\\",\\"quantity\\":1}]", "Receiver": "${ten_kh}", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "+84902197710", "SenderWardId": 0, "Status": 1, "TotalPrice": 0, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 0, "WardName": "${phuong}", "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": 0, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 1 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo đơn hàng thanh toán có bật giao hàng theo tên hàng hóa và id khách hàng - nhập thông tin giao hàng
    [Arguments]     ${product_name}    ${sdt_kh}    ${ten_kh}       ${dia_chi}=auto     ${phuong}=auto
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_id}    Get ID Khách hàng theo số điện thoại Kh     ${sdt_kh}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${dia_chi}    run keyword if     '${dia_chi}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${dia_chi}      catenate    Phố ${dia_chi}
    ${phuong}     run keyword if     '${phuong}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${phuong}       catenate    Phường ${phuong}
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${cus_id}, "DeliveryDetail": { "Address": "${dia_chi}", "ContactNumber": "${sdt_kh}", "DeliveryBy": 1001518731, "Height": 1, "Length": 1, "LocationId": 242, "Price": 0, "Products": "[{\\"name\\":\\"${product_name}\\",\\"quantity\\":1}]", "Receiver": "${ten_kh}", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "+84902197710", "SenderWardId": 0, "Status": 1, "TotalPrice": 0, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 0, "WardName": "${phuong}", "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": 0, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 1 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo đơn hàng thanh toán có tiền thừa trả khách
    [Arguments]     ${product_name}    ${sdt_kh}    ${ten_kh}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${cus_inf}        Get thông tin KH theo số điện thoại       ${sdt_kh}
    ${cus_id}     set variable    ${cus_inf}[0]
    ${dia_chi}    set variable    ${cus_inf}[3]
    ${phuong}     set variable    ${cus_inf}[4]
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${cus_id}, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": 0, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "Payments": [ { "Amount": 0, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 0 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo hóa đơn thanh toán có tiền khách thanh toán > Tổng tiền hàng - Tính vào công nợ
    [Arguments]     ${product_name}    ${sdt_kh}    ${ten_kh}     ${tien_khach_da_tra}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${cus_inf}        Get thông tin KH theo số điện thoại       ${sdt_kh}
    ${cus_id}     set variable    ${cus_inf}[0]
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${cus_id}, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "Payments": [ { "Amount": ${tien_khach_da_tra}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${tien_khach_da_tra}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 0 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo đơn hàng thanh toán có phương thức thanh toán = Thu tiền khi nhận hàng (COD)
    [Arguments]     ${product_name}    ${sdt_kh}    ${ten_kh}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${cus_inf}        Get thông tin KH theo số điện thoại       ${sdt_kh}
    ${cus_id}     set variable    ${cus_inf}[0]
    ${dia_chi}    set variable    ${cus_inf}[3]
    ${phuong}     set variable    ${cus_inf}[4]
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${cus_id}, "DeliveryDetail": { "Address": "${dia_chi}", "ContactNumber": "${sdt_kh}", "DeliveryBy": 1001518731, "Height": 1, "Length": 1, "LocationId": 242, "Price": 0, "Products": "[{"name":"${product_name}","quantity":1}]", "Receiver": "${ten_kh}", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "+84902197710", "SenderWardId": 0, "Status": 1, "TotalPrice": ${gia_ban}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 1, "WardName": "${phuong}", "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": 0, "UsingCod": 1 } }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo hóa đơn thanh toán khách lẻ có bật giao hàng theo tên hàng hóa
    [Arguments]     ${product_name}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "DeliveryDetail": { "Address": "", "ContactNumber": "", "DeliveryBy": 1001518731, "Height": 1, "Length": 1, "Price": 0, "Products": "[{"name":"${product_name}","quantity":1}]", "Receiver": "Khách lẻ", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "+84902197710", "SenderWardId": 0, "Status": 1, "TotalPrice": ${gia_ban}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 0, "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "Payments": [ { "Amount": ${gia_ban}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${gia_ban}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 1 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${InvoiceId}    get value from json    ${response.json()}       $.Id
    ${ma_don_hang}    get value from json    ${response.json()}       $.Code
    ${id_don_hang}    set variable    ${InvoiceId}[0]
    ${ma_don_hang}    set variable    ${ma_don_hang}[0]
    [Return]    ${response}

Tạo hóa đơn thanh toán giảm giá VND cho đơn hàng theo tên hàng hóa
    [Arguments]     ${product_name}     ${gia_giam}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${total_price}      evaluate    ${gia_ban}-${gia_giam}
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "Description": "", "Discount": ${gia_giam}, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "Payments": [ { "Amount": ${total_price}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${total_price}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${total_price}, "TotalInvoice": ${total_price}, "TotalPaymentInvoice": ${total_price}, "UsingCod": 0 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Tạo hóa đơn thanh toán giảm giá % cho đơn hàng theo tên hàng hóa
    [Arguments]     ${product_name}     ${%_discount}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    IF    ${%_discount}>100
    ${%_discount}   set variable     100
    END
    ${discount}    evaluate    ${gia_ban}*${%_discount}/100
    ${total_price}      evaluate    ${gia_ban}-${discount}
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "Description": "", "Discount": ${discount}, "DiscountRatio": ${%_discount}, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "Payments": [ { "Amount": ${total_price}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${total_price}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${total_price}, "TotalInvoice": ${total_price}, "TotalPaymentInvoice": ${total_price}, "UsingCod": 0 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Tạo đơn đặt hàng Tắt giao hàng và giảm giá theo %
    [Arguments]     ${sdt_kh}    ${ten_pham_kv}    ${so_luong_hh}    ${%_giam_gia}
    ### THÔNG TIN kh
    ${resp}    Get thông tin KH theo số điện thoại    ${sdt_kh}     YES
    ${ten_kh}    set variable     ${resp.json()['Data'][1]['Name']}
    ${Address}    set variable     ${resp.json()['Data'][1]['Address']}
    ${LocationId}    set variable     ${resp.json()['Data'][1]['LocationId']}
    ${WardName}    set variable     ${resp.json()['Data'][1]['WardName']}
    ${id_kh}    set variable     ${resp.json()['Data'][1]['Id']}
    ### THÔNG TIN HH
    ${id_hh}    Get ID hàng hóa theo tên hàng hóa     ${ten_pham_kv}
    ${resp}    get thông tin hàng hóa trên app     ${id_hh}    yes
    ${Code_hh}  set variable    ${resp.json()['Code']}
    ${BasePrice}  set variable    ${resp.json()['BasePrice']}
    ${tien_giam_gia}    evaluate     (${BasePrice}*${so_luong_hh}*${%_giam_gia})/100
    ${tien_hang}    evaluate     (${BasePrice}*${so_luong_hh})-${tien_giam_gia}
    ${UserId}    Lấy thông tin analysis user-statistic
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${body}    set variable     {"Order":{"TotalPaymentInvoice":0,"DeliveryDetail":{"Width":1,"ContactNumber":"${sdt_kh}","UsingPriceCod":0,"Status":1,"Receiver":"${ten_kh}","SenderLocationId":0,"TotalPrice":${tien_hang},"Address":"${Address}","LocationId":${LocationId},"WardName":"${WardName}","SenderWardId":0,"DeliveryDetail":"[{\\"name\\":\\"${ten_pham_kv}\\",\\"quantity\\":${so_luong_hh}}]","Height":1,"Weight":500,"SenderMobile":"+84902197710","Price":0,"UseDefaultPartner":false,"Type":0,"DeliveryBy":${DeliveryBy},"Length":1,"SenderAddress":""},"PaymingAmount":0,"CustomerId":${id_kh},"OrderDetails":[{"Discount":0,"Quantity":${so_luong_hh},"Price":${BasePrice},"ProductId":${id_hh},"OrderDetailId":0,"ProductCode":"${Code_hh}"}],"Description":"","Extra":"{\\"Amount\\":0,\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Method\\":{\\"Id\\":\\"Transfer\\",\\"Label\\":\\"Chuyển khoản\\"}}","Discount":${tien_giam_gia},"UsingCod":1,"SoldById":${UserId}[1],"DiscountRatio":${%_giam_gia},"BranchId":${branch_id},"SaleChannelId":0,"Status":0,"Total":0,"FromFbPos":false,"PriceBookId":0,"TotalInvoice":0}}
    log    ${body}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Lấy đơn đặt hàng trên màn hình đặt hàng
    ${bearertoken}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    Get REQUEST    session1    /fp/Orders?BranchIds=${branch_id}&Status=1%2C3&Top=20&orderby=-PurchaseDate&skip=0     # chỉ lấy 20 đơn
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Get thông tin đơn hàng theo id
    [Arguments]     ${id_don_hang}
    ${bearertoken}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    Get REQUEST    session1    /fp/orders/${id_don_hang}?Includes=User%2CBranch%2CSeller%2CCustomer    # chỉ lấy 20 đơn
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Hủy đơn đặt hàng trên màn hình đặt hàng
    [Arguments]     ${id_don_hang}
    ${bearertoken}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${response}    delete request    session1    /fp/Orders/${id_don_hang}?IsVoidPayment=1    # chỉ lấy 20 đơn
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}     Xóa dữ liệu thành công
    [Return]     ${response}

Tạo đơn đặt hàng có KH và tiền thừa trả khách
    [Arguments]     ${sdt_kh}    ${ten_pham_kv}    ${so_luong_hh}    ${khach_tt}
    ### THÔNG TIN kh
    ${resp}    Get thông tin KH theo số điện thoại    ${sdt_kh}     YES
    ${ten_kh}    set variable     ${resp.json()['Data'][1]['Name']}
    ${Address}    set variable     ${resp.json()['Data'][1]['Address']}
    ${LocationId}    set variable     ${resp.json()['Data'][1]['LocationId']}
    ${WardName}    set variable     ${resp.json()['Data'][1]['WardName']}
    ${id_kh}    set variable     ${resp.json()['Data'][1]['Id']}
    ### THÔNG TIN HH
    ${id_hh}    Get ID hàng hóa theo tên hàng hóa     ${ten_pham_kv}
    ${resp}    get thông tin hàng hóa trên app     ${id_hh}    yes
    ${Code_hh}  set variable    ${resp.json()['Code']}
    ${BasePrice}  set variable    ${resp.json()['BasePrice']}
    ${tien_hang}    evaluate     ${BasePrice}*${so_luong_hh}
    ${UserId}    Lấy thông tin analysis user-statistic
    ${ui_id}    generate random string     8
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${body}    set variable     {"Order":{"Uuid":"b5c9${ui_id}5-50d3a2abd6e7","FromFbPos":false,"SaleChannelId":0,"TotalPaymentInvoice":${tien_hang},"TotalInvoice":${tien_hang},"Discount":0,"Extra":"{\\"PriceBookId\\":{\\"Id\\":0,\\"Name\\":\\"Bảng giá chung\\"},\\"Method\\":{\\"Label\\":\\"Chuyển khoản\\",\\"Id\\":\\"Transfer\\"},\\"Amount\\":${khach_tt}}","OrderDetails":[{"ProductCode":"${Code_hh}","OrderDetailId":0,"Quantity":${so_luong_hh},"ProductId":1003458235,"Discount":0,"Uuid":"b5712a14-${ui_id}e275ed56","Price":${BasePrice}}],"Payments":[{"Amount":${tien_hang},"Id":-1,"Method":"Transfer"}],"SoldById":${UserId[1]},"Total":${tien_hang},"Description":"","Status":0,"BranchId":1001211712,"PaymingAmount":${tien_hang},"UsingCod":0,"CustomerId":${id_kh},"PriceBookId":0}}
        log    ${body}
    ${response}    post request    session1    /fp/orders?v=1    data=${body}
    log    ${response.json()}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Tạo đơn đặt hàng có Khách hàng và Tính vào công nợ
    [Arguments]     ${sdt_kh}    ${ten_pham_kv}    ${so_luong_hh}    ${tien_kh_tra}
    ### THÔNG TIN kh
    ${ui_id}    generate random string     8
    ${resp}    Get thông tin KH theo số điện thoại    ${sdt_kh}     YES
    ${ten_kh}    set variable     ${resp.json()['Data'][1]['Name']}
    ${Address}    set variable     ${resp.json()['Data'][1]['Address']}
    ${LocationId}    set variable     ${resp.json()['Data'][1]['LocationId']}
    ${WardName}    set variable     ${resp.json()['Data'][1]['WardName']}
    ${id_kh}    set variable     ${resp.json()['Data'][1]['Id']}
    ### THÔNG TIN HH
    ${id_hh}    Get ID hàng hóa theo tên hàng hóa     ${ten_pham_kv}
    ${resp}    get thông tin hàng hóa trên app     ${id_hh}    yes
    ${Code_hh}  set variable    ${resp.json()['Code']}
    ${BasePrice}  set variable    ${resp.json()['BasePrice']}
#    ${tien_giam_gia}    evaluate     (${BasePrice}*${so_luong_hh}
    ${tien_hang}    evaluate     ${BasePrice}*${so_luong_hh}
    ${UserId}    Lấy thông tin analysis user-statistic
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=True    max_retries=${max_retries}
    ${body}    set variable     {"Order":{"CustomerId":${id_kh},"FromFbPos":false,"Status":0,"Description":"","PriceBookId":0,"UsingCod":0,"SoldById":${UserId[1]},"TotalPaymentInvoice":${tien_hang},"Discount":0,"Total":${tien_hang},"OrderDetails":[{"ProductCode":"${Code_hh}","Quantity":${so_luong_hh},"ProductId":${id_hh},"Discount":0,"OrderDetailId":0,"Price":${BasePrice}}],"Uuid":"a2c7c2a6-${ui_id}1-5fefd81fe142","BranchId":${branch_id},"Payments":[{"Id":-1,"Amount":${tien_kh_tra},"Method":"Cash"}],"SaleChannelId":0,"TotalInvoice":${tien_hang},"Extra":"{\\"Amount\\":${tien_kh_tra},\\"PriceBookId\\":{\\"Name\\":\\"Bảng giá chung\\",\\"Id\\":0},\\"Method\\":{\\"Label\\":\\"Tiền mặt\\",\\"Id\\":\\"Cash\\"}}","PaymingAmount":${tien_kh_tra}}}
    log    ${body}
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Tạo đơn hàng với khách lẻ đã thanh toán - ship COD
    [Arguments]     ${product_name}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False    max_retries=${max_retries}
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "DeliveryDetail": { "Address": "", "ContactNumber": "", "DeliveryBy": 1001518731, "Height": 1, "Length": 1, "Price": 0, "Products": "[{\\"name\\":\\"${product_name}\\",\\"quantity\\":1}]", "Receiver": "Khách lẻ", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "+84902197710", "SenderWardId": 0, "Status": 1, "TotalPrice": ${gia_ban}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 1, "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 1 } }
    log    ${body}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Tạo đơn hàng với khách KV đã thanh toán - có giao hàng - trả thiếu
    [Arguments]     ${product_name}     ${sdt_kh}       ${so_tien_kh_tra}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_inf}        Get thông tin KH theo số điện thoại       ${sdt_kh}
    ${cus_id}     set variable    ${cus_inf}[0]
    ${cus_name}     set variable    ${cus_inf}[2]
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False    max_retries=${max_retries}
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${cus_id}, "DeliveryDetail": { "Address": "Minh khai", "ContactNumber": "0123456789", "DeliveryBy": 1001518731, "Height": 1, "Length": 1, "LocationId": 242, "Price": 0, "Products": "[{\\"name\\":\\"${product_name}\\",\\"quantity\\":1}]", "Receiver": "${cus_name}", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "+84902197710", "SenderWardId": 0, "Status": 1, "TotalPrice": ${gia_ban}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 0, "WardName": "Phường Thanh Lương", "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "Payments": [ { "Amount": ${so_tien_kh_tra}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${so_tien_kh_tra}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${so_tien_kh_tra}, "UsingCod": 1 } }
    log    ${body}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Tạo đơn hàng với khách KV đã thanh toán - không giao hàng - trả thiếu
    [Arguments]     ${product_name}     ${sdt_kh}       ${so_tien_kh_tra}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_inf}        Get thông tin KH theo số điện thoại       ${sdt_kh}
    ${cus_id}     set variable    ${cus_inf}[0]
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False    max_retries=${max_retries}
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${cus_id}, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "Payments": [ { "Amount": ${so_tien_kh_tra}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${so_tien_kh_tra}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${so_tien_kh_tra}, "UsingCod": 0 } }
    log    ${body}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Tạo đơn hàng lodate nhiều dòng
    [Arguments]     ${product_name}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${cus_inf}        Get thông tin KH theo số điện thoại       ${sdt_kh}
    ${cus_id}     set variable    ${cus_inf}[0]
    ${cus_name}     set variable    ${cus_inf}[2]
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearertoken}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False    max_retries=${max_retries}
    ${body}    catenate    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": 1007247312, "DeliveryDetail": { "Address": "", "Height": 1, "Length": 1, "OrderService": "", "Price": 0, "Products": "[{"name":"AutoFBPosProductLodate-(cái)","quantity":1},{"name":"AutoFBPosProductLodate-(cái)","quantity":1}]", "Receiver": "McVPb", "SenderAddress": "1", "SenderLocationId": 0, "SenderMobile": "0374656378", "SenderWardId": 0, "Status": 1, "TotalPrice": 99000, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 1, "Weight": 500, "Width": 1 }, "Discount": 0, "FromFbPos": true, "InvoiceDetails": [ { "Discount": 0, "IsBatchExpireControl": true, "IsMaster": true, "OrderDetailId": 0, "Price": 66000, "ProductBatchExpireId": 342076, "ProductCode": "AutoFBPosProductLodate", "ProductId": 2714639, "Quantity": 1 }, { "Discount": 33000, "DiscountRatio": 50, "IsBatchExpireControl": true, "IsMaster": false, "OrderDetailId": 0, "Price": 66000, "ProductBatchExpireId": 342076, "ProductCode": "AutoFBPosProductLodate", "ProductId": 2714639, "Quantity": 1 } ], "Payments": [ { "Amount": 99000, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": 99000, "PriceBookId": 0, "SaleChannelId": 369581, "SoldById": 1310980, "Total": 99000, "TotalInvoice": 99000, "TotalPaymentInvoice": 99000, "UsingCod": 1 } }
    log    ${body}
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}