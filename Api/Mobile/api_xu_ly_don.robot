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

*** Keywords ***
Get thông tin địa chỉ giao hàng theo id khách hàng
    [Arguments]     ${id_khach_hang}
    ${bearertoken}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearertoken}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    Get REQUEST    session1    /fp/customers/${id_khach_hang}/addressBooks
    log    ${response.json()}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

#Tạo hóa đơn bằng cách ấn thanh toán đơn hàng trong xử lý đơn
#    [Arguments]     ${product_name}     ${gia_giam}
#    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
#    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
#    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
#    ${total_price}      evaluate    ${gia_ban}-${gia_giam}
#    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "Description": "", "Discount": ${gia_giam}, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "Payments": [ { "Amount": ${total_price}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${total_price}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${total_price}, "TotalInvoice": ${total_price}, "TotalPaymentInvoice": ${total_price}, "UsingCod": 0 } }
#    log    ${body}
#    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
#    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False    max_retries=${max_retries}
#    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
#    log    ${response.json()}
#    log    ${response.text}
#    Should Be Equal As Strings    ${response.status_code}    200
#    [Return]    ${response}