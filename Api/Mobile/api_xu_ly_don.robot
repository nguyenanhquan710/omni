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
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Xử lý đơn bằng cách ấn thanh toán đơn hàng
    [Arguments]     ${product_name}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}     ${so_luong}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa        ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${payming_amount}        evaluate    ${so_luong}*${gia_ban}
    set test variable    ${payming_amount}      ${payming_amount}
    ${body}     catenate    { "Invoice": { "BranchId": ${BRANCH_ID}, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": ${OrderDetailId}, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": ${so_luong} } ], "OrderCode": "${ma_don_hang}", "OrderId": ${OrderId}, "Payments": [ { "Amount": ${payming_amount}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${payming_amount}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${payming_amount}, "TotalInvoice": ${payming_amount}, "TotalPaymentInvoice": ${payming_amount}, "UsingCod": 0 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xử lý đơn với khách KV có ship COD và thêm sản phẩm thanh toán
    [Arguments]     ${sdt_kh}     ${ten_hh_kv}     ${ten_hh_them_moi}     ${ma_don_hang}      ${OrderId}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_id}       Get ID Khách hàng theo số điện thoại Kh      ${sdt_kh}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa        ${ten_hh_kv}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${gia_ban_hh_ban_dau}      set variable    ${gia_ban}
    ${id_hang_hoa_them_moi}     Get ID hàng hóa theo tên hàng hóa     ${ten_hh_them_moi}
    ${product_code_hh_them_moi}    Get thông tin hàng hóa trên app         ${id_hang_hoa_them_moi}
    ${gia_ban_hh_them_moi}      set variable    ${gia_ban}
    ${total_price}      evaluate    ${gia_ban_hh_ban_dau}+${gia_ban_hh_them_moi}
    ${body}     catenate    { "Invoice": { "BranchId": ${BRANCH_ID}, "CustomerId": ${cus_id}[0], "DeliveryDetail": { "Address": "Minh khai", "BranchTakingAddressId": 1001111149, "BranchTakingAddressStr": "Phố Minh Khai, Phường Minh Khai, Quận Hai Bà Trưng, Hà Nội - 0912345678", "Comments": "", "ContactNumber": "0123456789", "ExpectedDeliveryText": "Giao thường", "Height": 1, "Length": 1, "LocationId": 242, "PartnerCode": "NJV", "PartnerDelivery": { "Code": "Standard", "Name": "Express", "Type": 2 }, "PartnerName": "NJV", "Price": ${gia_ban_hh_them_moi}, "Products": "[{\\"name\\":\\"${ten_hh_them_moi}\\",\\"quantity\\":1},{\\"name\\":\\"${ten_hh_kv}\\",\\"quantity\\":1}]", "Receiver": "kh test don hang", "SenderAddress": "Phố Minh Khai", "SenderLocationId": 242, "SenderMobile": "0912345678", "SenderWardId": 102, "ServiceAdd": "[{\\"Name\\":\\"Người gửi trả phí\\",\\"Value\\":\\"NGUOIGUI\\",\\"Code\\":\\"PaymentBy\\",\\"ViewType\\":\\"2\\"},{\\"Name\\":\\"Không cho xem hàng\\",\\"Value\\":\\"KHONGCHOXEMHANG\\",\\"Code\\":\\"ShipperNote\\",\\"ViewType\\":\\"0\\"}]", "ServiceCode": "Standard", "ServiceCodeText": "Express", "Status": 1, "TotalPrice": ${gia_ban_hh_them_moi}, "TotalProductPrice": ${total_price}, "Type": 0, "UseDefaultPartner": true, "UsingPriceCod": 1, "WardName": "Phường Thanh Lương", "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban_hh_them_moi}, "ProductCode": "${product_code_hh_them_moi}", "ProductId": ${id_hang_hoa_them_moi}, "Quantity": 1 }, { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban_hh_ban_dau}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "OrderCode": "${ma_don_hang}", "OrderId": ${OrderId}, "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${total_price}, "TotalInvoice": ${total_price}, "TotalPaymentInvoice": 0, "UsingCod": 1 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xử lý đơn bằng cách ấn thanh toán đơn hàng và không hoàn trả tạm ứng
    [Arguments]     ${sdt_kh}    ${product_name}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_id}       Get ID Khách hàng theo số điện thoại Kh      ${sdt_kh}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${body}     catenate    { "Invoice": { "BranchId": ${BRANCH_ID}, "CustomerId": ${cus_id}[0], "DepositReturn": 0, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": ${OrderDetailId}, "Price": ${gia_ban}, "ProductCode": "${product_code} ", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "OrderCode": "${ma_don_hang}", "OrderId": ${OrderId}, "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 0 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xử lý đơn bằng cách ấn thanh toán đơn hàng và tính vào công nợ
    [Arguments]     ${sdt_kh}    ${product_name}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_id}       Get ID Khách hàng theo số điện thoại Kh      ${sdt_kh}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${product_name}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${body}     catenate    { "Invoice": { "BranchId": ${BRANCH_ID}, "CustomerId": ${cus_id}[0], "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": ${OrderDetailId}, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1} ], "OrderCode": "${ma_don_hang}", "OrderId": ${OrderId}, "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": 0, "UsingCod": 0} }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xử lý đơn có giao hàng bằng việc thêm mới địa chỉ nhận hàng
    [Arguments]    ${ten_hh_kv}    ${ma_don_hang}      ${OrderId}     ${OrderDetailId}     ${ten_nguoi_nhan}=random     ${address}=random   ${contact_number}=random   ${phuong}=random
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${ten_hh_kv}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${random_number}         generate random string    8    [NUMBERS]
    ${contact_number}    set variable if    '${contact_number}'=='random'    09${random_number}    ${contact_number}
    ${ramdom_text}      generate random string    10    [LETTERS]
    ${ten_nguoi_nhan}    set variable if    '${ten_nguoi_nhan}'=='random'    ${ramdom_text}    ${ten_nguoi_nhan}
    ${ramdom_text}      generate random string    10    [LETTERS]
    ${address}    set variable if    '${address}'=='random'    ${ramdom_text}    ${address}
    ${ramdom_text}      generate random string    10    [LETTERS]
    ${phuong}    set variable if    '${phuong}'=='random'    ${ramdom_text}    ${phuong}
    ${body}     catenate    { "Invoice": { "BranchId": ${BRANCH_ID}, "DeliveryDetail": { "Address": "Phố ${address}", "ContactNumber": "${contact_number}", "DeliveryBy": 1001518731, "Height": 1, "Length": 1, "LocationId": 242, "Price": 0, "Products": "[{\\"name\\":\\"${ten_hh_kv}\\",\\"quantity\\":1}]", "Receiver": "${ten_nguoi_nhan}", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "+84902197710", "SenderWardId": 0, "Status": 1, "TotalPrice": ${gia_ban}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 1, "WardName": "Phường ${phuong}", "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": ${OrderDetailId}, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "OrderCode": "${ma_don_hang}", "OrderId": ${OrderId}, "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 1 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Hủy đơn hàng
    [Arguments]    ${id_don_hang}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    DELETE REQUEST    session1    /fp/Orders/${id_don_hang}?IsVoidPayment=1
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Hủy hóa đơn
    [Arguments]    ${invoices_id}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    DELETE REQUEST    session1    /fp/invoices/${invoices_id}?IsVoidPayment=1
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xử lý đơn bằng cách thay đổi số lượng HH và giảm giá HH trong đơn theo %
    [Arguments]     ${ten_hh_kv}     ${ma_don_hang}      ${OrderId}      ${so_luong}     ${so_luong_thay_doi}    ${%_gia_giam}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${ten_hh_kv}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${sl_tong}      evaluate    ${so_luong}+${so_luong_thay_doi}
    ${tong_tien}    evaluate    ${sl_tong}*${gia_ban}
    ${discount}    evaluate     ${tong_tien}*${%_gia_giam}/100
    ${amount}       evaluate    ${tong_tien}-${discount}
    ${body}     catenate    { "Invoice": { "BranchId": ${BRANCH_ID}, "Description": "", "Discount": ${discount}, "DiscountRatio": ${%_gia_giam}, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": ${sl_tong} } ], "OrderCode": "${ma_don_hang}", "OrderId": ${OrderId}, "Payments": [ { "Amount": ${amount}, "Id": -1, "Method": "Transfer" } ], "PaymingAmount": ${amount}, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${amount}, "TotalInvoice": ${amount}, "TotalPaymentInvoice": ${amount}, "UsingCod": 0 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xử lý đơn hàng đã thanh toán với khách hàng KV
    [Arguments]     ${sdt_kh}     ${ten_hh_kv}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_id}       Get ID Khách hàng theo số điện thoại Kh      ${sdt_kh}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${ten_hh_kv}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${body}     catenate    { "Invoice": { "BranchId": ${BRANCH_ID}, "CustomerId": ${cus_id}[0], "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": ${OrderDetailId}, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "OrderCode": "${ma_don_hang}", "OrderId": ${OrderId}, "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 0 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Get thông tin đơn hàng
    [Documentation]    ${input_order} dùng để search tìm đơn hàng/hóa đơn, có thể truyền vào mã đơn hàng/ mã hóa đơn
    [Arguments]     ${input_order}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_kiotapi}    headers=${headers}      verify=False
    ${response}    GET REQUEST    session1    /orders?search=${input_order}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Update thời gian bán của đơn hàng thường
    [Documentation]    ${time} truyền vào dạng 2022-12-12T16:42:00
    [Arguments]    ${ma_don_hang}       ${order_detail_id}       ${time}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${resp}      Get thông tin đơn hàng       ${ma_don_hang}
    ${id_hang_hoa}     get value from json      ${resp.json()}    $..item_id
    ${product_code}    get value from json      ${resp.json()}    $..item_sku
    ${so_luong}     get value from json      ${resp.json()}    $..variation_quantity_purchased
    ${price}    get value from json      ${resp.json()}    $..variation_original_price
    ${total_price}    get value from json      ${resp.json()}    $..TotalPrice
    ${order_id}    get value from json      ${resp.json()}    $..KvOrderId
    ${body}     catenate    { "Order": { "BranchId": ${BRANCH_ID}, "Description": "", "Discount": 0, "FromFbPos": false, "Id": ${order_id}[0], "OrderDetails": [ { "Discount": 0, "OrderDetailId": ${order_detail_id}, "Price": ${price}[0], "ProductCode": "${product_code}[0]", "ProductId": ${id_hang_hoa}[0], "Quantity": ${so_luong}[0]} ], "PriceBookId": 0, "PurchaseDate": "${time}", "SaleChannelId": 0, "SoldById": 1001324898, "Total": ${total_price}[0], "TotalInvoice": ${total_price}[0], "TotalPaymentInvoice": ${total_price}[0], "UsingCod": 0} }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/orders?v=1    data=${body}
    log    ${response.text}
    log    ${response.status_code}
    [Return]    ${response}

Xử lý đơn bằng cách xóa bớt hàng hóa của đơn đặt hàng khách lẻ đã thanh toán
    [Documentation]    truyền vào mã hàng hóa giữ lại thanh toán
    [Arguments]     ${ten_hh_kv}     ${ma_don_hang}      ${OrderId}     ${OrderDetailId}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa         ${ten_hh_kv}
    ${product_code}    Get thông tin hàng hóa trên app         ${id_hang_hoa}
    ${body}     catenate    { "Invoice": { "BranchId": ${BRANCH_ID}, "DepositReturn": 0, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": ${OrderDetailId}, "Price": ${gia_ban}, "ProductCode": "${product_code}", "ProductId": ${id_hang_hoa}, "Quantity": 1 } ], "OrderCode": "${ma_don_hang}", "OrderId": ${OrderId}, "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001324898, "Total": 0, "TotalInvoice": 0, "TotalPaymentInvoice": 0, "UsingCod": 0 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices?v=1    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Get thông tin hóa đơn theo id hóa đơn
    [Arguments]    ${invoice_id}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_kiotapi}    headers=${headers}      verify=False
    ${response}    GET REQUEST    session1    /invoices/${invoice_id}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xử lý đơn bằng cách chọn giao hàng
    [Arguments]     ${invoice_id}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}     catenate    {"Status": 2}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices/${invoice_id}/changeStatusDelivery    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xử lý đơn bằng cách chọn hoàn thành
    [Arguments]     ${invoice_id}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${body}     catenate    {"Status": 3}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/invoices/${invoice_id}/changeStatusDelivery    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xử lý đơn bằng cách tap btn thu tiền
    [Arguments]     ${invoice_id}    ${so_tien_thu}     ${sdt_kh}=0
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_inf}      run keyword if    '${sdt_kh}'!='0'      Get thông tin KH theo số điện thoại       ${sdt_kh}
    ${body1}     catenate    { "Method": "Cash", "Payments": [ { "Amount": ${so_tien_thu}, "InvoiceId": ${invoice_id}, "UnPaid": ${so_tien_thu} } ], "branchId": ${BRANCH_ID} }
    ${body2}    run keyword if    '${sdt_kh}'!='0'      catenate    { "CustomerId": ${cus_inf}[0], "Method": "Cash", "Payments": [ { "Amount": ${so_tien_thu}, "InvoiceId": ${invoice_id}, "UnPaid": ${so_tien_thu} } ], "branchId": ${BRANCH_ID} }
    ${body}    set variable if    '${sdt_kh}'=='0'    ${body1}    ${body2}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}      content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}      verify=False
    ${response}    POST REQUEST    session1    /fp/payments/delivery-fee-and-cod    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xử lý đơn bằng cách chọn hoàn thành và thu tiền
    [Arguments]    ${invoice_id}    ${so_tien_thu}
    Xử lý đơn bằng cách chọn hoàn thành         ${invoice_id}
    Xử lý đơn bằng cách tap btn thu tiền        ${invoice_id}    ${so_tien_thu}


