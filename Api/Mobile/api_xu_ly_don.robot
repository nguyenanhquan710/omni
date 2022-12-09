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

Xử lý đơn bằng cách ấn thanh toán đơn hàng
    [Arguments]     ${ma_hh_kv}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}     ${so_luong}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${id_hang_hoa}     Get ID hàng hóa KV theo mã hàng hóa     ${ma_hh_kv}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${payming_amount}        evaluate    ${so_luong}*${gia_ban}
    set test variable    ${payming_amount}      ${payming_amount}
    ${body}     catenate    { "Invoice": { "BranchId": ${BRANCH_ID}, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": ${OrderDetailId}, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": ${so_luong} } ], "OrderCode": "${ma_don_hang}", "OrderId": ${OrderId}, "Payments": [ { "Amount": ${payming_amount}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${payming_amount}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${payming_amount}, "TotalInvoice": ${payming_amount}, "TotalPaymentInvoice": ${payming_amount}, "UsingCod": 0 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.json()}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xử lý đơn với khách KV có ship COD và thêm sản phẩm thanh toán
    [Arguments]     ${sdt_kh}     ${ma_hh_kv}    ${ten_hh_kv}     ${ma_hh_them_moi}     ${ten_hh_them_moi}     ${ma_don_hang}      ${OrderId}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_id}       Get ID Khách hàng theo số điện thoại Kh      ${sdt_kh}
    ${id_hang_hoa}     Get ID hàng hóa KV theo mã hàng hóa     ${ma_hh_kv}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${gia_ban_hh_ban_dau}      set variable    ${gia_ban}
    ${id_hang_hoa_them_moi}     Get ID hàng hóa KV theo mã hàng hóa     ${ma_hh_them_moi}
    ${product_code_hh_them_moi}    Get thông tin hàng hóa trên app         ${id_hang_hoa_them_moi}
    ${gia_ban_hh_them_moi}      set variable    ${gia_ban}
    ${total_price}      evaluate    ${gia_ban_hh_ban_dau}+${gia_ban_hh_them_moi}
    ${body}     catenate    { "Invoice": { "BranchId": ${BRANCH_ID}, "CustomerId": ${cus_id}, "DeliveryDetail": { "Address": "Minh khai", "BranchTakingAddressId": 1001111149, "BranchTakingAddressStr": "Phố Minh Khai, Phường Minh Khai, Quận Hai Bà Trưng, Hà Nội - 0912345678", "Comments": "", "ContactNumber": "0123456789", "ExpectedDeliveryText": "Giao thường", "Height": 1, "Length": 1, "LocationId": 242, "PartnerCode": "NJV", "PartnerDelivery": { "Code": "Standard", "Name": "Express", "Type": 2 }, "PartnerName": "NJV", "Price": ${gia_ban_hh_them_moi}, "Products": "[{\\"name\\":\\"${ten_hh_them_moi}\\",\\"quantity\\":1},{\\"name\\":\\"${ten_hh_kv}\\",\\"quantity\\":1}]", "Receiver": "kh test don hang", "SenderAddress": "Phố Minh Khai", "SenderLocationId": 242, "SenderMobile": "0912345678", "SenderWardId": 102, "ServiceAdd": "[{\\"Name\\":\\"Người gửi trả phí\\",\\"Value\\":\\"NGUOIGUI\\",\\"Code\\":\\"PaymentBy\\",\\"ViewType\\":\\"2\\"},{\\"Name\\":\\"Không cho xem hàng\\",\\"Value\\":\\"KHONGCHOXEMHANG\\",\\"Code\\":\\"ShipperNote\\",\\"ViewType\\":\\"0\\"}]", "ServiceCode": "Standard", "ServiceCodeText": "Express", "Status": 1, "TotalPrice": ${gia_ban_hh_them_moi}, "TotalProductPrice": ${total_price}, "Type": 0, "UseDefaultPartner": true, "UsingPriceCod": 1, "WardName": "Phường Thanh Lương", "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban_hh_them_moi}, "ProductCode": "${product_code_hh_them_moi}", "ProductId": ${id_hang_hoa_them_moi}, "Quantity": 1 }, { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban_hh_ban_dau}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "OrderCode": "${ma_don_hang}", "OrderId": ${OrderId}, "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${total_price}, "TotalInvoice": ${total_price}, "TotalPaymentInvoice": 0, "UsingCod": 1 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.json()}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xử lý đơn bằng cách ấn thanh toán đơn hàng và không hoàn trả tạm ứng
    [Arguments]     ${sdt_kh}    ${ma_hh_kv}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}     ${so_luong}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_id}       Get ID Khách hàng theo số điện thoại Kh      ${sdt_kh}
    ${id_hang_hoa}     Get ID hàng hóa KV theo mã hàng hóa     ${ma_hh_kv}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    set test variable    ${payming_amount}      ${payming_amount}
    ${body}     catenate    { "Invoice": { "BranchId": ${BRANCH_ID}, "CustomerId": ${cus_id}, "DepositReturn": 0, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": ${OrderDetailId}, "Price": ${gia_ban}, "ProductCode": "${product_code} ", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "OrderCode": "${ma_don_hang}", "OrderId": ${OrderId}, "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 0 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.json()}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}