*** Settings ***
Resource      ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../../Api/Mobile/api_hang_hoa.robot
Resource      ../../../../Api/Mobile/api_dang_nhap.robot
Resource      ../../../../Api/Mobile/api_don_hang.robot
Resource      ../../../../Api/Mobile/api_nhap_hang.robot
Resource      ../../../../Api/Mobile/api_nha_cung_cap.robot
Resource      ../../../../Common/Lib/common_keywords.robot
*** Variables ***
${hh_kv_2}              Kẹo chipchip
${hh_kv_1}              hàng đơn vị tính 1
${nha_cung_cap_1}       Nhà CC Auto 001
*** Keywords ***
Kiểm tra công nợ đối với đơn thanh toán 1 phần
    [Arguments]    ${nha_cc}    ${ma_phieu_nhap}    ${tien_chua_thanh_toan}
    ${res}    Lấy thông tin công nợ nhà cung cấp    ${nha_cc}
    ${check}    Get Value From Json     ${res.json()}    $..Data[?(@.DocumentCode=='PC${ma_phieu_nhap}')].Balance
    should not be equal as numbers     ${check}[0]    ${tien_chua_thanh_toan}

Kiểm tra hàng hóa KV đã được tạo
    [Arguments]     ${ten_hang_hoa}    ${nhom_hang}
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if    '${id_hang_hoa}'=='0'    Tạo hàng hóa trên app    ${ten_hang_hoa}    ${nhom_hang}

Kiểm tra phiếu nhập hàng đã thanh toán 1 phần
    [Arguments]      ${id_phieu_nh_hang}    ${so_tien_da_thanh_toan}    ${giam_gia_phieu_nhap}=0
    ${res}    Lấy thông tin chi tiết phiếu nhập hàng theo id          ${id_phieu_nh_hang}
    ${tong_tien_hang}    set variable     ${res.json()['PurchaseOrderDetails'][0]['SubTotal']}
    ${tong_tien_hang}     convert to integer     ${tong_tien_hang}
    ${tien_sau_giam_gia}    evaluate     ${tong_tien_hang}-${giam_gia_phieu_nhap}
    should contains     ${res.text}    "PaidAmount":${so_tien_da_thanh_toan}     "Total":${tien_sau_giam_gia}
    ${tien_chua_thanh_toan}    evaluate     ${tong_tien_hang}-${giam_gia_phieu_nhap}-${so_tien_da_thanh_toan}
    set test variable     ${tien_chua_thanh_toan}    ${tien_chua_thanh_toan}

Kiểm tra hiển thị mặc định của danh sách nhập hàng
    [Documentation]     Mở màn hình Nhập hàng hiển thị danh sách phiếu nhập hàng có trạng thái đã nhập hàng trong tháng này
    ${res}    Lấy thông tin màn hình đơn nhập hàng
    ${date}    get value from json     ${res.json()}    $..Data..CreatedDate
    log     ${date}
    ${check}    set variable if     ${date}    ${date}[0]    0
    run keyword if    '${check}'=='0'    fail     Không có phiếu nhập hàng trong tháng
    ${curent_date}    get current date
    ${curent_date}    convert date    ${curent_date}    %Y-%m
    FOR     ${i}    IN    @{date}
        Should contain     ${i}    ${curent_date}
    END

Kiểm tra phiếu nhập hàng ở tab đã hủy
    [Arguments]    ${ma_phieu_nhap}
    ${resp}    Lấy thông tin phiếu nhập hàng đã bị hủy
    should contain    ${resp.text}    ${ma_phieu_nhap}

So sánh công nợ
    [Documentation]     ${check_condition}    so sánh lớn hơn điền ${check_condition}=more   so sánh nhỏ hơn điền ${check_condition}=less    bằng điền  ${check_condition}=equal
    [Arguments]     ${check_condition}    ${cn_truoc}    ${cn_sau}    ${check_number}
    ${check}    evaluate    ${cn_sau}-${cn_truoc}
    run keyword if     '${check_condition}'=='more'    should be equal     ${check}     ${check_number}
    ...    ELSE IF     '${check_condition}'=='less'    should be equal     ${check}      -${check_number}
    ...    ELSE IF     '${check_condition}'=='equal'    should be equal as strings    ${check}      0
    ...    ELSE         fail    Nhập sai check_condition

Kiểm tra lịch sử nhập hàng
    [Arguments]    ${ten_ncc}    ${check_condition}=contain     @{check_msg}    # or not contain
    ${resp}    Lấy thông tin lịch sử nhập hàng    ${ten_ncc}
    run keyword if     '${check_condition}'=='contain'    should contains     ${resp.text}    @{check_msg}
    run keyword if     '${check_condition}'!='contain'    should not contains     ${resp.text}    @{check_msg}

Lấy thông tin công nợ sau khi nhập hàng
    [Arguments]     ${ten_ncc}    ${ma_nh_hang}
    ${resp}    Lấy thông tin công nợ nhà cung cấp theo mã nhập hàng    ${ten_ncc}    ${ma_nh_hang}
    set test variable     ${cong_no_sau}    ${resp['Balance']}
    set test variable      ${tien_nhap_hang_sau}        ${resp['Value']}

Lấy thông tin công nợ hiện tại
    [Arguments]     ${ten_ncc}    ${ten_cong_no}=cong_no_1
    ${resp}    Lấy thông tin công nợ nhà cung cấp    ${ten_ncc}
    set test variable      ${${ten_cong_no}}        ${resp.json()['Total3Value']}
    set test variable      ${tien_nhap_hang_1}        ${resp.json()['Data'][0]['Value']}

Kiểm tra phiếu hàng không trên màn hình nhập hàng
    [Arguments]     ${check_inf}
    ${resp}    Lấy thông tin màn hình đơn nhập hàng
    should not contain     ${resp}

Lấy thông tin phiếu hàng vừa tạo
    ${resp}    Lấy thông tin màn hình đơn nhập hàng
    set test variable     ${ma_phieu_nh_hang}    ${resp.json()['Data'][0]['Code']}
    set test variable     ${id_phieu_nh_hang}    ${resp.json()['Data'][0]['Id']}

Kiểm tra hàng hóa đã thay đổi tồn đúng sau nhập hàng
    [Arguments]     ${ton_truoc}    ${ton_sau}    ${sl_nhap_hang}
    ${check}    evaluate     ${ton_sau}-${ton_truoc}
    should be equal as strings     ${check}    ${sl_nhap_hang}

Lấy tồn kho hàng hóa
    [Arguments]     ${ten_hh}    ${set_ton_kho}=ton_kho
    ${ton_kho}    Lấy thông tin tồn kho hh KV    ${ten_hh}
    set test variable     ${${set_ton_kho}}    ${ton_kho}

Lấy Bearer token
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    set suite variable    ${bearer}     ${bearer}

Kiểm tra nhóm hàng KV đã được tạo
    [Arguments]    ${ten_nhom_hang}
    ${id_nhom_hang}    Get ID nhóm hàng theo tên    ${ten_nhom_hang}
    run keyword if    '${id_nhom_hang}'=='0'    Tạo nhóm hàng     ${ten_nhom_hang}

Kiểm tra không cho đặt hàng khi vượt tồn kho
    [Arguments]    ${product_id}
    run keyword and ignore error     Tạo đơn đặt hàng theo id hàng hóa   ${product_id}
    Should Be Equal As Strings    ${response.status_code}    420
    Should contains    ${response.text}    test het ton kho: Đặt hàng quá số lượng cho phép

Kiểm tra hàng hóa đơn vị tính + phân loại đã được tạo
    [Arguments]     ${ten_hang_hoa}    ${nhom_hang}
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if    '${id_hang_hoa}'=='0'    Tạo hàng hóa đơn vị tính + phân loại trên app    ${ten_hang_hoa}    ${nhom_hang}    ma_hh=auto    gia_von=1000    gia_ban=10000    ton_kho=1000