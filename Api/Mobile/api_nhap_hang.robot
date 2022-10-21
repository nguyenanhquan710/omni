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
Resource          ../../Common/Lib/list_dictionary.robot
*** Variables ***
*** Keywords ***
Tạo phiếu nhập hàng mới với nhiều sản phẩm
    [Documentation]     ${phuong_thuc_thanh_toan}    = Transfer (Chuyển khoản, hoặc Cash (tiền mặt))
    [Arguments]       ${nha_cc}    ${giam_gia_phieu_nhap}      ${so_lương_hh_nhap}    ${phuong_thuc_thanh_toan}=no    ${so_tien_thanh_toan}=no     @{list_ten_hh}
    ${sl_hh}    get length     ${list_ten_hh}
    ${sl1}    evaluate     ${so_lương_hh_nhap}/${sl_hh}
    ${sl2}    set variable     0
    @{data_pr}    create list
    FOR    ${i}    IN    @{list_ten_hh}
        ${sl2}    run keyword if     '${i}'!='${list_ten_hh}[-1]'    evaluate     ${sl2}+${sl1}     ELSE     set variable    ${sl2}
        ${sl3}    run keyword if     '${i}'=='${list_ten_hh}[-1]'   evaluate    ${so_lương_hh_nhap}-${sl2}    ELSE     set variable    ${sl2}
        ${so_luong}    set variable if     '${i}'=='${list_ten_hh}[-1]'    ${sl3}    ${sl1}
        ${id_hh}    Get ID hàng hóa theo tên hàng hóa     ${i}
        ${resp}    Get thông tin hàng hóa trên app    ${id_hh}
        ${pr_code}     set variable     ${resp.json()['Code']}
        ${price}     set variable     ${resp.json()['Cost']}
        ${price}    convert to integer     ${price}
        append to list    ${data_pr}    { "Discount":0, "Id":${id_hh}, "ProductCode":"${pr_code}", "ProductId":${id_hh}, "Price":${price}, "ProductName":"${i}", "Quantity":${so_luong} }
    END
    log    ${data_pr}
    ${data_pr}    convert list to string    ${data_pr}
    ${Retailer_id}    ${user_id}    Lấy thông tin analysis user-statistic
    ${response}    Lấy thông tin nhà cung cấp     ${nha_cc}
    ${supplier_id}    set variable     ${response.json()['Data'][0]['Id']}
    ${uu_id}    generate random string     8
    ${body1}    catenate     {"Complete":true,"PurchaseOrder":{"Discount":${giam_gia_phieu_nhap},"UserId":${user_id},"Status":3,"PurchaseOrderDetails":[${data_pr}],"Id":0,"BranchId":${branch_id},"PaidAmount":0,"SupplierId":${supplier_id}}}
    ${body2}    catenate     {"Complete":true,"PurchaseOrder":{"Discount":${giam_gia_phieu_nhap},"UserId":${user_id},"Status":3,"PurchaseOrderDetails":[${data_pr}],"Uuid":"50f9541c${uu_id}1bfeee4","Id":0,"BranchId":${branch_id},"PurchasePayments":{"Method":"${phuong_thuc_thanh_toan}","Amount":${so_tien_thanh_toan},"AccountId":0,"Id":0},"PaidAmount":${so_tien_thanh_toan},"SupplierId":${supplier_id}}}
    ${body}    set variable if    '${phuong_thuc_thanh_toan}'=='no'    ${body1}      ${body2}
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

Lấy thông tin chi tiết phiếu nhập hàng theo id
    [Arguments]     ${id_phieu_nhap}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1    fp/purchase-orders/${id_phieu_nhap}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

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
    [Documentation]     ${phuong_thuc_thanh_toan}    = Transfer (Chuyển khoản, hoặc Cash (tiền mặt))
    [Arguments]    ${ten_hh}    ${so_luong_hh}    ${giam_gia_phieu_nhap}     ${nha_cc}    ${phuong_thuc_thanh_toan}=no    ${so_tien_thanh_toan}=no
    ${id_hh}    Get ID hàng hóa theo tên hàng hóa     ${ten_hh}
    ${resp}    Get thông tin hàng hóa trên app    ${id_hh}
    ${pr_code}     set variable     ${resp.json()['Code']}
    ${price}     set variable     ${resp.json()['Cost']}
    ${price}    convert to integer     ${price}
    ${Retailer_id}    ${user_id}    Lấy thông tin analysis user-statistic
    ${response}    Lấy thông tin nhà cung cấp     ${nha_cc}
    ${supplier_id}    set variable     ${response.json()['Data'][0]['Id']}
    ${uu_id}    generate random string     8
    ${body1}    catenate     {"Complete":true,"PurchaseOrder":{"Discount":${giam_gia_phieu_nhap},"UserId":${user_id},"Status":3,"PurchaseOrderDetails":[{"Discount":0,"Id":${id_hh},"ProductCode":"${pr_code}","ProductId":${id_hh},"Price":${price},"ProductName":"${ten_hh}","Quantity":${so_luong_hh}}],"Id":0,"BranchId":${branch_id},"PaidAmount":0,"SupplierId":${supplier_id}}}
    ${body2}    catenate     {"Complete":true,"PurchaseOrder":{"Discount":${giam_gia_phieu_nhap},"UserId":${user_id},"Status":3,"PurchaseOrderDetails":[{"Discount":0,"Id":${id_hh},"ProductCode":"${pr_code}","ProductId":${id_hh},"Price":${price},"ProductName":"${ten_hh}","Quantity":${so_luong_hh}}],"Uuid":"50f9541c${uu_id}1bfeee4","Id":0,"BranchId":${branch_id},"PurchasePayments":{"Method":"${phuong_thuc_thanh_toan}","Amount":${so_tien_thanh_toan},"AccountId":0,"Id":0},"PaidAmount":${so_tien_thanh_toan},"SupplierId":${supplier_id}}}
    ${body}    set variable if    '${phuong_thuc_thanh_toan}'=='no'    ${body1}      ${body2}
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