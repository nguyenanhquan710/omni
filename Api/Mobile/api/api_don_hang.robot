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
${endpoint_create_order}                      /fp/invoices?v=1
#${endpoint_delete_order}                     /fp/invoices/${id_don_hang}?IsVoidPayment=1
${endpoint_payments}                          /fp/payments

*** Keywords ***
Tạo đơn hàng khách KV thanh toán đã giao
    [Arguments]
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${CustomerId}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${ProductCode}", "ProductId": ${ProductId}, "Quantity": 1} ], "Payments": [ { "Amount": ${price}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${price}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${price}, "TotalInvoice": ${price}, "TotalPaymentInvoice": ${price}, "UsingCod": 0} }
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
    [Arguments]
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${ProductCode}", "ProductId": ${ProductId}, "Quantity": 1} ], "Payments": [ { "Amount": ${price}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${price}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${price}, "TotalInvoice": ${price}, "TotalPaymentInvoice": ${price}, "UsingCod": 0} }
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
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${ma_hh}", "ProductId": ${id_hh}, "Quantity": 1} ], "Payments": [ { "Amount": ${gia_ban}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${gia_ban}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 0} }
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
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${CustomerId}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${ma_hh}", "ProductId": ${id_hh}, "Quantity": 1} ], "Payments": [ { "Amount": ${gia_ban}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${gia_ban}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 0} }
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

Tạo đơn hàng chưa thanh toán với khách hàng KV test công nợ
    [Arguments]
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}    set variable     { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${id_khach_hang_test_cong_no}, "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${price}, "ProductCode": "${ProductCode}", "ProductId": ${ProductId}, "Quantity": 1, } ], "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${price}, "TotalInvoice": ${price}, "TotalPaymentInvoice": ${price}, "UsingCod": 0, } }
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
