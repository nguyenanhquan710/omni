*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Resource          ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource          api_dang_nhap.robot
Resource          api_khach_hang.robot
*** Variables ***
${endpoint_create_order}                        /fp/invoices?v=1
#${endpoint_delete_order}                       /fp/invoices/${id_don_hang}?IsVoidPayment=1
${endpoint_tab_da_giao}                         /orders?tab=shipped&page=1&limit=25&platform=ShopeeOrder%2CKvOrder&sortBy=UpdatedAt&sortDirection=desc&search=&canceledTabFilter=to-cancel
${endpoint_tab_dang_giao}                       /orders?tab=shipped&page=1&limit=25&platform=ShopeeOrder%2CKvOrder&sortBy=UpdatedAt&sortDirection=desc&search=&canceledTabFilter=to-cancel
${endpoint_tab_da_xu_ly}                        /orders?tab=processed&page=1&limit=25&platform=ShopeeOrder%2CKvOrder&sortBy=UpdatedAt&sortDirection=desc&search=&canceledTabFilter=to-cancel
${endpoint_tab_chua_xu_ly}                      /orders?tab=unprocessed&page=1&limit=25&platform=ShopeeOrder%2CKvOrder&sortBy=UpdatedAt&sortDirection=desc&search=&canceledTabFilter=to-cancel
#${endpoint_delete_order}                       /fp/invoices/${id_don_hang}?IsVoidPayment=1
${Endpoint_kiotapi}                             https://kol.kiotapi.com
${endpoint_create_order}                        /fp/invoices?v=1
${endpoint_payments}                            /fp/payments
${endpoint_kiotapi_orders_tabdagiao}            /orders?canceledTabFilter=to-cancel&limit=20&page=1&platform=KvOrder%2CShopeeOrder&sortBy=UpdatedAt&sortDirection=desc&tab=shipped

*** Keywords ***
Update lại số lượng sản phẩm, Bật giao hàng và click Hoàn thành đơn tại tab chưa xử lý
    [Arguments]    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}    #${ghi_chu}= Đơn hàng được sửa lại số lượng hàng hóa
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${ui_id}    generate random string     8    [LETTERS][NUMBERS]
    ${body}    catenate    {"Invoice":{"addToAccount":"","BranchId":${BranchId},"CreatedBy":1001325154,"CreatedByGivenName":"Hoang Thi Sinh","CreatedDate":"","CustomerId":${cus_inf}[0],"DeliveryDetail":{"Address":"","AutoWeight":true,"BranchTakingAddressId":-1,"branchTakingAddressJson":"{\\\"address\\\":\\\"\\\",\\\"branchId\\\":${BranchId},\\\"check\\\":false,\\\"contactNumber\\\":\\\"84374656378\\\",\\\"createdBy\\\":0,\\\"createdDate\\\":\\\"\\\",\\\"default\\\":false,\\\"deliveryInfoes\\\":[],\\\"id\\\":-1,\\\"locationId\\\":0,\\\"locationName\\\":\\\"\\\",\\\"modifiedDate\\\":\\\"\\\",\\\"retailerId\\\":0,\\\"sTT\\\":0,\\\"wardId\\\":0,\\\"wardName\\\":\\\"\\\"}","BranchTakingAddressStr":", ,  - 84374656378","ContactNumber":"${sdt_kh}","Coupon":"","DeliveryBy":1001518991,"Height":1,"isFirstChangeCod":false,"Length":1,"LocationName":"","numExtraServiceTip":"","NumberOrderServiceAdds":[],"OriginalCod":0.0,"PartnerDeliverys":{"Code":"DT0001","Id":1001518991,"IsActive":true,"isDeleted":false,"LocationId":-1,"Name":"Đối tác mặc định","PartnerDeliveryGroupDetails":[],"TotalCodNeedPayment":0.0,"TotalCost":0.0,"TotalDebt":0.0,"TotalInvoiceCost":0.0,"TotalInvoicePayment":0.0,"TotalInvoiced":0.0,"TotalInvoices":0.0,"TotalWeight":0.0,"Type":0},"PartnerName":"","Price":0.0,"Products":"[{\\\"name\\\":\\\"Sp Test Auto 6\\\",\\\"quantity\\\":3.0}]","Receiver":"${cus_inf}[2]","RequestWidgetJson":"","SenderAddress":"","SenderLocationId":0,"SenderMobile":"84374656378","SenderWardId":0,"Status":1,"TotalPrice":0.0,"Type":0,"TypeName":"","UseDefaultPartner":false,"UsingPriceCod":1,"WardName":"","Weight":500.0,"Width":1},"Description":"","Discount":0.0,"FromFbPos":false,"Id":-1,"InvoiceDetails":[{"BasePrice":32000.0,"Discount":0.0,"IsLotSerialControl":false,"IsRewardPoint":false,"Note":"","OrderDetailId":1002295956,"Price":32000.0,"ProductCode":"SP000057","ProductId":1003314287,"ProductName":"Sp Test Auto 6","Quantity":3.0,"Unit":"","Uuid":"AndroidFBPOS5b0227aa-e309-4a2e-9d42-22687d50f4de"}],"InvoiceOrderSurcharges":[],"OrderCode":"${ma_don_hang}","OrderId":${id_don_hang},"PayingAmount":0.0,"Payments":[{"AccountId":1001111359,"Amount":0.0,"Id":-1,"Method":"Transfer"}],"RetailerId":1329460,"SaleChannelId":0,"SoldById":1001325154,"SubTotal":0.0,"Surcharge":0.0,"Total":64000.0,"TotalBeforeDiscount":96000.0,"Type":1,"UsingCod":1,"Uuid":"AndroidFBPOS1355b422-1da2-${ui_id}6"}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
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
    [Arguments]    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}    ${ghi_chu}= Đơn hàng được sửa lại số lượng hàng hóa
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${ui_id}    generate random string     8    [LETTERS][NUMBERS]
    ${body}    set variable     {"Invoice":{"addToAccount":"","BranchId":${BranchId},"CreatedBy":1001325154,"CreatedByGivenName":"Hoang Thi Sinh","CreatedDate":"","CustomerId":${cus_inf}[0],"Description":"${ghi_chu}","Discount":0.0,"FromFbPos":false,"Id":-1,"InvoiceDetails":[{"BasePrice":32000.0,"Discount":0.0,"IsLotSerialControl":false,"IsRewardPoint":false,"Note":"","OrderDetailId":1002295879,"Price":32000.0,"ProductCode":"SP000057","ProductId":1003314287,"ProductName":"Sp Test Auto 6","Quantity":3.0,"Unit":"","Uuid":"AndroidFBPOSd0f8e-${ui_id}-3c1d2e17591b"}],"InvoiceOrderSurcharges":[],"OrderCode":"${ma_don_hang}","OrderId":${id_don_hang},"PayingAmount":64000.0,"Payments":[{"AccountId":1001111359,"Amount":64000.0,"Id":-1,"Method":"Transfer"}],"RetailerId":1329460,"SaleChannelId":0,"SoldById":1001325154,"SubTotal":0.0,"Surcharge":0.0,"Total":64000.0,"TotalBeforeDiscount":96000.0,"Type":1,"UsingCod":0,"Uuid":"AndroidFBPOSe3ae104a-a2d1-41e3-${ui_id}"}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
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
    [Arguments]    ${sdt_kh}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${ui_id}    generate random string     8    [LETTERS][NUMBERS]
    ${body}    set variable     { "Amount": 0.0, "Complete": false, "MakeInvoice": false, "Order": { "BranchId": ${BranchId}, "BranchName": "", "Code": "", "Complete": false, "CreatedBy": 1001325154, "CreatedDate": "", "CustomerId": ${cus_inf}[0], "CustomerName": "${cus_inf}[2]", "Description": "", "Discount": 0.0, "Extra": "{\\"Amount\\":0.0,\\"Method\\":{\\"Id\\":\\"Cash\\",\\"Label\\":\\"Tiền mặt\\"},\\"PriceBookId\\":{\\"ForAllCusGroup\\":false,\\"ForAllUser\\":false,\\"Id\\":-1,\\"IsActive\\":false,\\"isDeleted\\":false,\\"IsGlobal\\":false,\\"Name\\":\\"\\"}}", "FromFbPos": false, "Id": -1, "InvoiceOrderSurcharges": [], "IsOffline": false, "OrderDetails": [ { "BasePrice": 32000.0, "CoConditionGiftPoint": false, "Discount": 0.0, "Id": -1, "Note": "", "OrderId": -1, "Price": 32000.0, "ProductCode": "SP000057", "ProductId": 1003314287, "ProductName": "Sp Test Auto 6", "Quantity": 1.0, "RetailerId": -1, "Uuid": "" } ], "PaidAmount": 0.0, "PayingAmount": 32000.0, "Payments": [ { "AccountId": 1001111359, "Amount": 32000.0, "Id": -1, "Method": "Transfer" } ], "Point": -1, "PurchaseDate": "", "RetailerId": 1329460, "SaleChannelId": 0, "SoldById": 1001325154, "Status": 0, "Statusvalue": "", "SubTotal": 0.0, "Surcharge": 0.0, "Total": 32000.0, "TotalBeforeDiscount": 32000.0, "TotalPayment": 0.0, "TotalQuantity": 0.0, "Uuid": "AndroidFBPOSbf75cb2a${ui_id}" } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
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

Lấy Danh sách đơn hàng tại tab đã giao
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    https://kol.kiotapi.com    headers=${headers}
    ${response}    get request    session1    ${endpoint_tab_da_giao}    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${response}    convert to string    ${response.json()}
    ${DS_hoa_don}    get regexp matches      ${response}    HD\\d+
    log    ${DS_hoa_don}
    [Return]    ${DS_hoa_don}

Lấy Danh sách đơn hàng tại tab đang giao
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    https://kol.kiotapi.com    headers=${headers}
    ${response}    get request    session1    ${endpoint_tab_dang_giao}    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${response}    convert to string    ${response.json()}
    ${DS_hoa_don}    get regexp matches      ${response}    HD\\d+
    log    ${DS_hoa_don}
    [Return]    ${DS_hoa_don}

Lấy Danh sách đơn hàng tại tab đã xử lý
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    https://kol.kiotapi.com    headers=${headers}
    ${response}    get request    session1    ${endpoint_tab_da_xu_ly}    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${response}    convert to string    ${response.json()}
    ${DS_hoa_don}    get regexp matches      ${response}    HD\\d+
    log    ${DS_hoa_don}
    [Return]    ${DS_hoa_don}

Lấy Danh sách đơn hàng tại tab chưa xử lý
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    https://kol.kiotapi.com    headers=${headers}
    ${response}    get request    session1    ${endpoint_tab_chua_xu_ly}    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${response}    convert to string    ${response.json()}
    ${DS_don_hang}    get regexp matches      ${response}    DH\\d+
    log    ${DS_don_hang}
    [Return]    ${DS_don_hang}

Tạo đơn đặt hàng với Khách lẻ, tắt giao hàng
    [Documentation]
    [Arguments]     ${id_hh}    ${ma_hh}    ${ten_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${ui_id}    generate random string      8    [LETTERS][NUMBERS]
    ${body}    set variable     {"Amount":0.0,"Complete":false,"MakeInvoice":false,"Order":{"BranchId":${BranchId},"BranchName":"","Code":"","Complete":false,"CreatedBy":1001325154,"CreatedDate":"","Description":"","Discount":0.0,"Extra":"{\\"Amount\\":0.0,\\"Method\\":{\\"Id\\":\\"Cash\\",\\"Label\\":\\"Tiền mặt\\"},\\"PriceBookId\\":{\\"ForAllCusGroup\\":false,\\"ForAllUser\\":false,\\"Id\\":-1,\\"IsActive\\":false,\\"isDeleted\\":false,\\"IsGlobal\\":false,\\"Name\\":\\"\\"}}","FromFbPos":false,"Id":-1,"InvoiceOrderSurcharges":[],"IsOffline":false,"OrderDetails":[{"BasePrice":${gia_ban},"CoConditionGiftPoint":false,"Discount":0.0,"Id":-1,"Note":"","OrderId":-1,"Price":${gia_ban},"ProductCode":"${ma_hh}","ProductId":${id_hh},"ProductName":"${ten_hh}","Quantity":1.0,"RetailerId":-1,"Uuid":""}],"PaidAmount":0.0,"PayingAmount":${gia_ban},"Payments":[{"AccountId":1001111367,"Amount":${gia_ban},"Id":-1,"Method":"Transfer"}],"Point":-1,"PurchaseDate":"","RetailerId":${RetailerId},"SaleChannelId":0,"SoldById":1001325154,"Status":0,"Statusvalue":"","SubTotal":0.0,"Surcharge":0.0,"Total":${gia_ban},"TotalBeforeDiscount":${gia_ban},"TotalPayment":0.0,"TotalQuantity":0.0,"Uuid":"AndroidFBPOS8${ui_id}858-d668-85b"}}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json;
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    /fp/orders      data=${body}
    log    ${response.json()}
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
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${ui_id}    generate random string      8    [LETTERS][NUMBERS]
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json;
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    delete request    session1    /fp/orders/${id_don_hang}?IsVoidPayment=true
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${response}    convert to string     ${response.json()}
    should contain    ${response}    Xóa dữ liệu thành công
    log to console      Xóa dữ liệu ${id_don_hang} thành công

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

Tạo đơn hàng chưa thanh toán có chọn khách hàng và bật giao hàng
    [Arguments]     ${sdt_kh}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${ui_id}    generate random string      8    [NUMBERS]
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${body}    catenate    {"Amount":0.0,"Complete":false,"MakeInvoice":false,"Order":{"BranchId":${BranchId},"BranchName":"","Code":"","Complete":false,"CreatedBy":1001325154,"CreatedDate":"","CustomerId":${cus_inf}[0],"CustomerName":"${cus_inf}[2]","DeliveryDetail":{"Address":"aaaaaa","AutoWeight":true,"BranchTakingAddressId":-1,"branchTakingAddressJson":"{\\"address\\":\\"\\",\\"branchId\\":1001211968,\\"check\\":false,\\"contactNumber\\":\\"84374656378\\",\\"createdBy\\":0,\\"createdDate\\":\\"\\",\\"default\\":false,\\"deliveryInfoes\\":[],\\"id\\":-1,\\"locationId\\":0,\\"locationName\\":\\"\\",\\"modifiedDate\\":\\"\\",\\"retailerId\\":0,\\"sTT\\":0,\\"wardId\\":0,\\"wardName\\":\\"\\"}","BranchTakingAddressStr":", ,  - 84374656378","ContactNumber":"${sdt_kh}","Coupon":"","DeliveryBy":1001518991,"Height":1,"isFirstChangeCod":false,"Length":1,"numExtraServiceTip":"","NumberOrderServiceAdds":[],"OriginalCod":0.0,"PartnerDeliverys":{"Code":"DT0001","Id":1001518991,"IsActive":true,"isDeleted":false,"LocationId":-1,"Name":"Đối tác mặc định","PartnerDeliveryGroupDetails":[],"TotalCodNeedPayment":0.0,"TotalCost":0.0,"TotalDebt":0.0,"TotalInvoiceCost":0.0,"TotalInvoicePayment":0.0,"TotalInvoiced":0.0,"TotalInvoices":0.0,"TotalWeight":0.0,"Type":0},"PartnerName":"","Price":0.0,"Products":"[{\\"name\\":\\"${ten_hh}\\",\\"quantity\\":1.0}]","Receiver":"${cus_inf}[2]","RequestWidgetJson":"","SenderAddress":"","SenderLocationId":0,"SenderMobile":"84374656378","SenderWardId":0,"Status":1,"TotalPrice":0.0,"Type":0,"TypeName":"","UseDefaultPartner":false,"UsingPriceCod":1,"Weight":500.0,"Width":1},"Description":"","Discount":0.0,"Extra":"{\\"Amount\\":0.0,\\"Method\\":{\\"Id\\":\\"Cash\\",\\"Label\\":\\"Tiền mặt\\"},\\"PriceBookId\\":{\\"ForAllCusGroup\\":false,\\"ForAllUser\\":false,\\"Id\\":-1,\\"IsActive\\":false,\\"isDeleted\\":false,\\"IsGlobal\\":false,\\"Name\\":\\"\\"}}","FromFbPos":false,"Id":-1,"InvoiceOrderSurcharges":[],"IsOffline":false,"OrderDetails":[{"BasePrice":${gia_ban},"CoConditionGiftPoint":false,"Discount":0.0,"Id":-1,"Note":"","OrderId":-1,"Price":${gia_ban},"ProductCode":"${ma_hh}","ProductId":${id_hh},"ProductName":"${ten_hh}","Quantity":1.0,"RetailerId":-1,"Uuid":""}],"PaidAmount":0.0,"PayingAmount":0.0,"Payments":[{"AccountId":1001111377,"Amount":0.0,"Id":-1,"Method":"Transfer"}],"Point":-1,"PurchaseDate":"","RetailerId":${RetailerId},"SaleChannelId":0,"SoldById":1001325154,"Status":0,"Statusvalue":"","SubTotal":0.0,"Surcharge":0.0,"Total":${gia_ban},"TotalBeforeDiscount":${gia_ban},"TotalPayment":0.0,"TotalQuantity":0.0,"UsingCod":1,"Uuid":"AndroidFBPOS561${ui_id}b-ad8e-3c6c6124"}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    /fp/orders?      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${InvoiceId}    get value from json    ${response.json()}       $.Id
    ${ma_don_hang}    get value from json    ${response.json()}       $.Code
    ${InvoiceId}    set variable    ${InvoiceId}[0]
    ${ma_don_hang}    set variable    ${ma_don_hang}[0]
    [Return]    ${ma_don_hang}    ${InvoiceId}

Xử lý đơn tại tab chưa xử lý click hoàn thành thanh toán đơn chưa trả tiền
    [Arguments]    ${sdt_kh}    ${ma_don_hang}    ${id_don_hang}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${ui_id}    generate random string     8    [LETTERS][NUMBERS]
    ${body}     catenate    { "Invoice": { "BranchId": ${BranchId}, "CustomerId": ${cus_inf}[0], "DeliveryDetail": { "Address": "aaaaaa", "ContactNumber": "0345213569", "DeliveryBy": 1001518991, "Height": 1, "Length": 1, "OrderService": "", "Price": 0, "Products": "[{"name":"Auto Test So 1","quantity":1}]", "Receiver": "${cus_inf}[2]", "SenderAddress": "", "SenderLocationId": 0, "SenderMobile": "84374656378", "SenderWardId": 0, "Status": 1, "TotalPrice": ${gia_ban}, "Type": 0, "UseDefaultPartner": false, "UsingPriceCod": 1, "Weight": 500, "Width": 1 }, "Description": "", "Discount": 0, "FromFbPos": false, "InvoiceDetails": [ { "Discount": 0, "OrderDetailId": 0, "Price": ${gia_ban}, "ProductCode": "${ma_hh}", "ProductId": ${id_hh}, "Quantity": 1} ], "OrderCode": "${ma_don_hang}", "OrderId": ${id_don_hang}, "PaymingAmount": 0, "PriceBookId": 0, "SaleChannelId": 0, "SoldById": 1001325154, "Total": ${gia_ban}, "TotalInvoice": ${gia_ban}, "TotalPaymentInvoice": ${gia_ban}, "UsingCod": 1 } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    /fp/invoices?v=1      data=${body}
    log    ${response.json()}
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
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${ui_id}    generate random string     8    [LETTERS][NUMBERS]
    ${body}     catenate    {"Invoice":{"addToAccount":"","BranchId":${BranchId},"CreatedBy":1001325154,"CreatedByGivenName":"Hoang Thi Sinh","CreatedDate":"","CustomerId":${cus_inf}[0],"DeliveryDetail":{"Address":"aaaaaa","AutoWeight":true,"BranchTakingAddressId":-1,"branchTakingAddressJson":"{\\"address\\":\\"\\",\\"branchId\\":${BranchId},\\"check\\":false,\\"contactNumber\\":\\"84374656378\\",\\"createdBy\\":0,\\"createdDate\\":\\"\\",\\"default\\":false,\\"deliveryInfoes\\":[],\\"id\\":-1,\\"locationId\\":0,\\"locationName\\":\\"\\",\\"modifiedDate\\":\\"\\",\\"retailerId\\":0,\\"sTT\\":0,\\"wardId\\":0,\\"wardName\\":\\"\\"}","BranchTakingAddressStr":", ,  - 84374656378","ContactNumber":"${sdt_kh}","Coupon":"","DeliveryBy":1001518991,"Height":1,"isFirstChangeCod":false,"Length":1,"LocationId":7,"LocationName":"An Giang - Huyện An Phú","numExtraServiceTip":"","NumberOrderServiceAdds":[],"OriginalCod":0.0,"PartnerDeliverys":{"Code":"DT0001","Id":1001518991,"IsActive":true,"isDeleted":false,"LocationId":-1,"Name":"Đối tác mặc định","PartnerDeliveryGroupDetails":[],"TotalCodNeedPayment":0.0,"TotalCost":0.0,"TotalDebt":0.0,"TotalInvoiceCost":0.0,"TotalInvoicePayment":0.0,"TotalInvoiced":0.0,"TotalInvoices":0.0,"TotalWeight":0.0,"Type":0},"PartnerName":"","Price":0.0,"Products":"[{\\"name\\":\\"${ten_hh}\\",\\"quantity\\":1.0}]","Receiver":"${cus_inf}[2]","RequestWidgetJson":"","SenderAddress":"","SenderLocationId":0,"SenderMobile":"84374656378","SenderWardId":0,"Status":1,"TotalPrice":0.0,"Type":0,"TypeName":"","UseDefaultPartner":false,"UsingPriceCod":1,"WardId":10447,"WardName":"Thị trấn An Phú","Weight":500.0,"Width":1},"Description":"","Discount":0.0,"FromFbPos":false,"Id":-1,"InvoiceDetails":[{"BasePrice":${gia_ban},"Discount":0.0,"IsLotSerialControl":false,"IsRewardPoint":false,"Note":"","OrderDetailId":1002297710,"Price":${gia_ban},"ProductCode":"${ma_hh}","ProductId":${id_hh},"ProductName":"${ten_hh}","Quantity":1.0,"Unit":"","Uuid":"AndroidFBPOS1fa31724-2df5-41c3-8133-da858d898811"}],"InvoiceOrderSurcharges":[],"OrderCode":"${ma_don_hang}","OrderId":${id_don_hang},"PayingAmount":0.0,"Payments":[{"AccountId":1001111377,"Amount":0.0,"Id":-1,"Method":"Transfer"}],"RetailerId":${RetailerId},"SaleChannelId":0,"SoldById":1001325154,"SubTotal":0.0,"Surcharge":0.0,"Total":${gia_ban},"TotalBeforeDiscount":${gia_ban},"Type":1,"UsingCod":1,"Uuid":"AndroidFBPOSa74a9${ui_id}9b5e33335aba"}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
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

Click hoàn thành và thu tiền hóa đơn tại tab đã xử lý
    [Arguments]    ${sdt_kh}    ${InvoiceId}    ${gia_ban}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${body}     catenate    {"branchId":${BranchId},"CustomerId":${cus_inf}[0],"Method":"Cash","Payments":[{"Amount":${gia_ban},"InvoiceId":${InvoiceId},"UnPaid":${gia_ban}}]}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json
    Create Session    session1    https://api-mobileprem.kiotonline.com    headers=${headers}    verify=True
    ${response}    post request    session1    /fp/payments      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    Create Session    session2    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1   /fp/invoices/${InvoiceId}/changeStatusDelivery?Status=3
    should contain    ${response.text}    Success

Tạo đơn hàng đã thanh toán có giao hàng và KH xác định
    [Arguments]    ${sdt_kh}    ${id_hh}     ${ten_hh}    ${ma_hh}    ${gia_ban}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_inf}    Get thông tin KH theo số điện thoại    ${sdt_kh}
    ${ui_id}    generate random string      8    [NUMBERS]
    ${body}    catenate    {"Amount":0.0,"Complete":false,"MakeInvoice":false,"Order":{"BranchId":${BranchId},"BranchName":"","Code":"","Complete":false,"CreatedBy":1001325154,"CreatedDate":"","CustomerId":${cus_inf}[0],"CustomerName":"${cus_inf}[2]","DeliveryDetail":{"Address":"aaaaaa","AutoWeight":true,"BranchTakingAddressId":-1,"branchTakingAddressJson":"{\\"address\\":\\"\\",\\"branchId\\":${BranchId},\\"check\\":false,\\"contactNumber\\":\\"${User_Name}\\",\\"createdBy\\":0,\\"createdDate\\":\\"\\",\\"default\\":false,\\"deliveryInfoes\\":[],\\"id\\":-1,\\"locationId\\":0,\\"locationName\\":\\"\\",\\"modifiedDate\\":\\"\\",\\"retailerId\\":0,\\"sTT\\":0,\\"wardId\\":0,\\"wardName\\":\\"\\"}","BranchTakingAddressStr":", ,  - ${User_Name}","ContactNumber":"${sdt_kh}","Coupon":"","DeliveryBy":1001518991,"Height":1,"isFirstChangeCod":false,"Length":1,"numExtraServiceTip":"","NumberOrderServiceAdds":[],"OriginalCod":0.0,"PartnerDeliverys":{"Code":"DT0001","Id":1001518991,"IsActive":true,"isDeleted":false,"LocationId":-1,"Name":"Đối tác mặc định","PartnerDeliveryGroupDetails":[],"TotalCodNeedPayment":0.0,"TotalCost":0.0,"TotalDebt":0.0,"TotalInvoiceCost":0.0,"TotalInvoicePayment":0.0,"TotalInvoiced":0.0,"TotalInvoices":0.0,"TotalWeight":0.0,"Type":0},"PartnerName":"","Price":0.0,"Products":"[{\\"name\\":\\"Sp Test Auto 6\\",\\"quantity\\":1.0}]","Receiver":"${cus_inf}[2]o","RequestWidgetJson":"","SenderAddress":"","SenderLocationId":0,"SenderMobile":"${User_Name}","SenderWardId":0,"Status":1,"TotalPrice":0.0,"Type":0,"TypeName":"","UseDefaultPartner":false,"UsingPriceCod":1,"Weight":500.0,"Width":1},"Description":"","Discount":0.0,"Extra":"{\\"Amount\\":0.0,\\"Method\\":{\\"Id\\":\\"Cash\\",\\"Label\\":\\"Tiền mặt\\"},\\"PriceBookId\\":{\\"ForAllCusGroup\\":false,\\"ForAllUser\\":false,\\"Id\\":-1,\\"IsActive\\":false,\\"isDeleted\\":false,\\"IsGlobal\\":false,\\"Name\\":\\"\\"}}","FromFbPos":false,"Id":-1,"InvoiceOrderSurcharges":[],"IsOffline":false,"OrderDetails":[{"BasePrice":${gia_ban},"CoConditionGiftPoint":false,"Discount":0.0,"Id":-1,"Note":"","OrderId":-1,"Price":${gia_ban},"ProductCode":"${ma_hh}","ProductId":${id_hh},"ProductName":"${ten_hh}","Quantity":1.0,"RetailerId":-1,"Uuid":""}],"PaidAmount":0.0,"PayingAmount":${gia_ban},"Payments":[{"AccountId":1001111377,"Amount":${gia_ban},"Id":-1,"Method":"Transfer"}],"Point":-1,"PurchaseDate":"","RetailerId":${RetailerId},"SaleChannelId":0,"SoldById":1001325154,"Status":0,"Statusvalue":"","SubTotal":0.0,"Surcharge":0.0,"Total":${gia_ban},"TotalBeforeDiscount":${gia_ban},"TotalPayment":0.0,"TotalQuantity":0.0,"UsingCod":1,"Uuid":"AndroidFBPOS427565e${ui_id}6f04e8f150a1"}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    /fp/orders?      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${InvoiceId}    get value from json    ${response.json()}       $.Id
    ${ma_don_hang}    get value from json    ${response.json()}       $.Code
    ${InvoiceId}    set variable    ${InvoiceId}[0]
    ${ma_don_hang}    set variable    ${ma_don_hang}[0]
    [Return]    ${ma_don_hang}    ${InvoiceId}

Click hoàn thành với đơn đã trả tiền tại tab Đã xử lý
    [Arguments]    ${InvoiceId}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session2    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1   /fp/invoices/${InvoiceId}/changeStatusDelivery?Status=3
    Should Be Equal As Strings    ${response.status_code}    200
    should contain    ${response.text}    Success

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