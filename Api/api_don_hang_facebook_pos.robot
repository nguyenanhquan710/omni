*** Settings ***
Resource          api_access.robot
Resource          api_facebook_pos.robot
Resource          Api/Pos_Online/api_facebook_pos.robot
Resource          Api/api_dathang.robot

*** Keywords ***
Get Sale Channel Id
    [Arguments]    ${ten_kenh_ban}
    ${headers}    Create Dictionary      Authorization=${fb_pos_bearertoken}     branchid=${BRANCH_ID}    Content-type=application/json     retailer=${RETAILER_NAME}
    Create Session    lolo1     ${URL}   headers=${headers}    verify=True      timeout=${timeout}     max_retries=${max_retries}
    ${response}     Get Request    lolo1      /api/salechannel
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${Sale_channel_id}    Get Data From Response Json      ${response.json()}     $..Data[?(@.Name=='${ten_kenh_ban}')].Id
    [Return]    ${Sale_channel_id}

Tạo đơn đặt hàng lodate trên facebook pos
    [Arguments]     ${ten_kenh_ban}    ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json     retailer=${RETAILER_NAME}
    ${data}     set variable    {"Order":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"SaleChannelId": ${Sale_channel_id},"OrderDetails":[{"BasePrice":340000,"IsRewardPoint":true,"Note":"","Price":340000,"ProductId":${product_id},"ProductBatchExpireId": null,"Quantity":${so_luong_ban}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":340000,"AccountId":0}],"Status":1,"Total":340000,"addToAccount":"0","PayingAmount":340000,"TotalBeforeDiscount":340000,"FromFbPos":true}}
    Log    ${data}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/orders   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    ${ma_dh_fbpos}     Get Data From Response Json    ${resp.json()}      $.Code
    [Return]     ${ma_dh_fbpos}

Tạo hóa đơn lodate trên facebook pos
    [Arguments]     ${ten_kenh_ban}    ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${get_id_lo}    Get id lo tab Lo - HSD frm API     ${product_code}   ${input_tenlo}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"SaleChannelId": ${Sale_channel_id},"InvoiceDetails":[{"BasePrice":100000,"Price":100000,"ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    ${ma_hd_fbpos}     Get Data From Response Json    ${resp.json()}      $.Code
    [Return]     ${ma_hd_fbpos}

Tạo hóa đơn lodate có nhiều dòng trên facebook pos
    [Arguments]     ${ten_kenh_ban}    ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${get_id_lo}    Get id lo tab Lo - HSD frm API     ${product_code}   ${input_tenlo}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"SaleChannelId": ${Sale_channel_id},"InvoiceDetails":[{"BasePrice":100000,"Price":100000,"Note":"ghi chú dòng 1","ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}},{"BasePrice":50000,"Price":50000,"Note":"ghi chú dòng 2","ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    ${ma_hd_fbpos}     Get Data From Response Json    ${resp.json()}      $.Code
    [Return]     ${ma_hd_fbpos}

Tạo hóa đơn lodate với số lượng bán > số lượng lô tồn trên facebook pos
    [Arguments]     ${ten_kenh_ban}    ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${get_id_lo}    Get id lo tab Lo - HSD frm API     ${product_code}   ${input_tenlo}
    ${get_ExpireDate_lo}    Get ExpireDate lo tab Lo - HSD frm API        ${product_code}   ${input_tenlo}
    ${check_enddate}        get regexp matches    ${get_ExpireDate_lo}      \\d{4}-\\d{2}-\\d{2}
    ${ExpireDate_lo}        Convert date          ${check_enddate}[0]      result_format=%d/%m/%Y
    ${get_ton_kho_lo}       Get Onhand Lot in tab Lo - HSD frm API        ${product_code}    ${input_tenlo}
    ${so_luong_ban}         Evaluate     ${get_ton_kho_lo}+1
    ${headers}      Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}         set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"SaleChannelId": ${Sale_channel_id},"InvoiceDetails":[{"BasePrice":100000,"Price":100000,"Note":"ghi chú dòng 1","ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}},{"BasePrice":50000,"Price":50000,"Note":"ghi chú dòng 2","ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Contain    ${resp.text}     số lô ${ten_lo} - ${ExpireDate_lo} không đủ số lượng tồn kho.

Tạo hóa đơn lodate từ đơn đặt hàng trên facebook pos
    [Arguments]     ${ten_kenh_ban}    ${ma_dh}    ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong_ban}
    ${product_id}   Get product id thr API    ${product_code}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${Sale_channel_id}     Get Sale Channel Id     ${ten_kenh_ban}
    ${get_id_order}        Get Order Id Thr API    ${ma_dh}
    ${get_id_lo}    Get id lo tab Lo - HSD frm API     ${product_code}   ${input_tenlo}
    ${data}     set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien}, "SaleChannelId": ${Sale_channel_id},"OrderCode": "${ma_dh}","OrderId":"${get_id_order}","InvoiceDetails":[{"BasePrice":100000,"Price":100000,"ProductId":${product_id},"ProductBatchExpireId":${get_id_lo},"Quantity":${so_luong_ban}}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    ${ma_hd_fbpos}     Get Data From Response Json    ${resp.json()}      $.Code
    [Return]     ${ma_hd_fbpos}