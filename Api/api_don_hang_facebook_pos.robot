*** Settings ***
Resource          api_access.robot
Resource          api_facebook_pos.robot
Resource          Api/Pos_Online/api_facebook_pos.robot

*** Keywords ***

Tạo hóa đơn lodate trên facebook pos
    [Arguments]    ${ten_page}      ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${page_id}          Lấy pageId trong danh sách facebook page    ${ten_page}
    ${conversation_id}  Lấy id tin nhắn đầu tiên                    ${page_id}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${get_id_lo}    Get id lo tab Lo - HSD frm API     ${product_code}   ${input_tenlo}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"InvoiceDetails":[{"BasePrice":100000,"Price":100000,"ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    [Return]    ${resp.json()['Code']}

Tạo hóa đơn lodate có nhiều dòng trên facebook pos
    [Arguments]    ${ten_page}      ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${page_id}          Lấy pageId trong danh sách facebook page    ${ten_page}
    ${conversation_id}  Lấy id tin nhắn đầu tiên                    ${page_id}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${get_id_lo}    Get id lo tab Lo - HSD frm API     ${product_code}   ${input_tenlo}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"InvoiceDetails":[{"BasePrice":100000,"Price":100000,"Note":"ghi chú dòng 1","ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}},{"BasePrice":50000,"Price":50000,"Note":"ghi chú dòng 2","ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    [Return]    ${resp.json()['Code']}