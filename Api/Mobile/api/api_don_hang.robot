*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Resource          ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource          api_dang_nhap.robot
*** Variables ***
${Endpoint_mobile}                            https://api-mobileprem.kiotonline.com
${Endpoint_kiotapi}                           https://kol.kiotapi.com
${endpoint_create_order}                      /fp/invoices?v=1
#${endpoint_delete_order}                     /fp/invoices/${id_don_hang}?IsVoidPayment=1
${endpoint_payments}                          /fp/payments
${endpoint_kiotapi_orders_tabdagiao}          /orders?canceledTabFilter=to-cancel&limit=20&page=1&platform=KvOrder%2CShopeeOrder&sortBy=UpdatedAt&sortDirection=desc&tab=shipped

*** Keywords ***
Tạo đơn hàng khách KV thanh toán đã giao
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${CustomerId}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${ProductCode}", "ProductId": ${ProductId}, "Quantity": 1} ], "Payments": [ { "Amount": ${price}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${price}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${price}, "TotalInvoice": ${price}, "TotalPaymentInvoice": ${price}, "UsingCod": 0} }
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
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
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${ProductCode}", "ProductId": ${ProductId}, "Quantity": 1} ], "Payments": [ { "Amount": ${price}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${price}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${price}, "TotalInvoice": ${price}, "TotalPaymentInvoice": ${price}, "UsingCod": 0} }
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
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
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    delete request    session1    /fp/invoices/${id_don_hang}?IsVoidPayment=1
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo đơn hàng khách lẻ với sản phẩm vừa tạo
    [Arguments]     ${id_hh}    ${ma_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${ma_hh}", "ProductId": ${id_hh}, "Quantity": 1} ], "Payments": [ { "Amount": ${gia_ban}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${gia_ban}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 0} }
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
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
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${CustomerId}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${ma_hh}", "ProductId": ${id_hh}, "Quantity": 1} ], "Payments": [ { "Amount": ${gia_ban}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${gia_ban}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 0} }
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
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

Tạo đơn hàng khách KV có trạng thái 'đang giao' với sản phẩm vừa tạo
    [Arguments]     ${id_hh}    ${ma_hh}    ${gia_ban}      ${ten_hh}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}      set variable    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${CustomerId}, "DeliveryDetail": { "Address": "${Customer_address}", "ContactNumber": "${Customer_phone}", "DeliveryBy": 1001518731, "Height": 1, "Length": 1, "OrderService": "", "Price": 0, "Products": "[{"name":"auto create hh ${ten_hh}","quantity":1}]", "Receiver": "${CustomerName}", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "${SenderMobile}", "SenderWardId": 0, "Status": 1, "TotalPrice": ${gia_ban}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 1, "Weight": 500, "Width": 1 }, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${ma_hh}", "ProductId": ${id_hh}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 1 } }
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    ${endpoint_create_order}      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${StatusValue}    get value from json      ${response.json()}    $.StatusValue
    Should Be Equal As Strings    ${StatusValue}    ['Đang xử lý']
    ${id_don_hang}    get value from json      ${response.json()}    $.Id
    ${id_don_hang}    convert to string    ${id_don_hang}
    ${id_don_hang}    remove string    ${id_don_hang}   [       ]
    set test variable       ${id_don_hang}     ${id_don_hang}
    [Return]    ${id_don_hang}

Tạo đơn hàng chưa thanh toán với khách hàng KV test công nợ
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${id_khach_hang_test_cong_no}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${ProductCode}", "ProductId": ${ProductId}, "Quantity": 1, } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${price}, "TotalInvoice": ${price}, "TotalPaymentInvoice": ${price}, "UsingCod": 0, } }
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    ${endpoint_create_order}      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${InvoiceId}    get value from json    ${response.json()}       $.Id
    ${InvoiceId}    set variable    ${InvoiceId}[0]
    [Return]    ${InvoiceId}

Thanh toán công nợ
    [Arguments]    ${id_khach_hang}     ${InvoiceId}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}    set variable     { "BranchId": ${BranchId}, "CustomerId": ${id_khach_hang}, "Method": "Cash", "Payments": [ { "Amount": ${price}, "InvoiceId": ${InvoiceId}, "UnPaid": ${price} } ] }
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    ${endpoint_payments}         data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo đơn hàng khách lẻ chưa thu tiền ở trạng thái đang giao
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "DeliveryDetail": { "Address": "", "ContactNumber": "", "DeliveryBy": 1001518731, "Height": 1, "Length": 1, "OrderService": "", "Price": 0, "Products": "[{"name":"${Product_name}","quantity":1}]", "Receiver": "", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "${SenderMobile}", "SenderWardId": 0, "Status": 1, "TotalPrice": ${price} , "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 1, "Weight": 500, "Width": 1 }, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${ProductCode}", "ProductId": ${ProductId}, "Quantity": 1 } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": ${SoldById}, "Total": ${price}, "TotalInvoice": ${price}, "TotalPaymentInvoice": ${price}, "UsingCod": 1 } }
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    ${endpoint_create_order}         data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${InvoiceId}    get value from json    ${response.json()}       $.Id
    ${InvoiceId}    set variable    ${InvoiceId}[0]
    ${Code}         get value from json    ${response.json()}       $.Code
    ${Code}         set variable    ${Code}[0]
    [Return]    ${InvoiceId}        ${Code}

Click button hoàn thành để chuyển đơn hàng sang tab Đã giao với trạng thái 'giao thành công'
    [Arguments]    ${InvoiceId}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    /fp/invoices/${InvoiceId}/changeStatusDelivery?Status=3
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200

Get thông tin đơn hàng đầu tiên trong tab Đã giao
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_kiotapi}    headers=${headers}    verify=True
    ${response}    get request    session1    ${endpoint_kiotapi_orders_tabdagiao}
    log    ${response.json()}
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
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    get request    session1    /fp/invoices/${id_don_hang}?Includes=Customer%2CInvoiceDetails
    log    ${response.json()}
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
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    delete request    session1    /fp/invoices/${id_don_hang}?IsVoidPayment=1
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200