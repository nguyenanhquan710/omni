*** Settings ***
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Library           JSONLibrary
Resource          api_dang_nhap.robot
Resource          api_man_hinh_tong_quan.robot
Resource          api_hang_hoa.robot
Resource          api_nha_cung_cap.robot
*** Variables ***
*** Keywords ***
Lấy thông tin phiếu nhập hàng đã bị hủy
    [Documentation]     Status=4
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1    fp/purchase-orders?Status=4&skip=0&top=20
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Xóa phiếu nhập hàng
    [Arguments]     ${id_phieu_nhap}
    #URL: https://api-mobileprem.kiotonline.com/fp/purchase-orders?IsVoidPayment=1&id=1001974699
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Delete     session1    /fp/purchase-orders?IsVoidPayment=1&id=${id_phieu_nhap}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Lấy thông tin màn hình đơn nhập hàng
    [Documentation]     Màn hình đơn nhập KHÔNG Có Đơn bị hủy    Status=3
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1    /fp/purchase-orders?Status=3&skip=0&top=20
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Tạo phiếu nhập hàng mới
    [Arguments]    ${ten_hh}    ${so_luong_hh}    ${giam_gia_phieu_nhap}     ${nha_cc}
    ${id_hh}    Get ID hàng hóa theo tên hàng hóa     ${ten_hh}
    ${resp}    Get thông tin hàng hóa trên app    ${id_hh}
    ${pr_code}     set variable     ${resp.json()['Code']}
    ${price}     set variable     ${resp.json()['BasePrice']}
    ${price}    convert to integer     ${price}
    ${Retailer_id}    ${user_id}    Lấy thông tin analysis user-statistic
    ${response}    Lấy thông tin nhà cung cấp     ${nha_cc}
    ${supplier_id}    set variable     ${response.json()['Data'][0]['Id']}
    ${body}    catenate     {"Complete":true,"PurchaseOrder":{"Discount":${giam_gia_phieu_nhap},"UserId":${user_id},"Status":3,"PurchaseOrderDetails":[{"Discount":0,"Id":${id_hh},"ProductCode":"${pr_code}","ProductId":${id_hh},"Price":${price},"ProductName":"${ten_hh}","Quantity":${so_luong_hh}}],"Id":0,"BranchId":${branch_id},"PaidAmount":0,"SupplierId":${supplier_id}}}
    log     ${body}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Post request    session1    /fp/purchase-orders    data=${body}
    log    ${response.text}
    Log    ${response.request.body}
    Should Be Equal As Strings    ${response.status_code}    200
    ${ma_nhap_hang}    set variable     ${response.json()['Code']}
    [Return]     ${ma_nhap_hang}    ${response}

Tạo phiếu nhập hàng mới không nhập nhà cung cấp
    [Arguments]    ${ten_hh}    ${so_luong_hh}    ${giam_gia_phieu_nhap}     #${nha_cc}=
    ${id_hh}    Get ID hàng hóa theo tên hàng hóa     ${ten_hh}
    ${resp}    Get thông tin hàng hóa trên app    ${id_hh}
    ${pr_code}     set variable     ${resp.json()['Code']}
    ${price}     set variable     ${resp.json()['BasePrice']}
    ${price}    convert to integer     ${price}
    ${Retailer_id}    ${user_id}    Lấy thông tin analysis user-statistic
#    ${response}    Lấy thông tin nhà cung cấp     ${nha_cc}
#    ${supplier_id}    set variable     ${response.json()['Data'][0]['Id']}
    ${body}    catenate     {"Complete":true,"PurchaseOrder":{"Discount":${giam_gia_phieu_nhap},"UserId":${user_id},"Status":3,"PurchaseOrderDetails":[{"Discount":0,"Id":${id_hh},"ProductCode":"${pr_code}","ProductId":${id_hh},"Price":${price},"ProductName":"${ten_hh}","Quantity":${so_luong_hh}}],"Id":0,"BranchId":${branch_id},"PaidAmount":0}}
    log     ${body}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Post request    session1    /fp/purchase-orders    data=${body}
    log    ${response.text}
    Log    ${response.request.body}
    Should Be Equal As Strings    ${response.status_code}    200
    ${ma_nhap_hang}    set variable     ${response.json()['Code']}
    [Return]     ${ma_nhap_hang}    ${response}