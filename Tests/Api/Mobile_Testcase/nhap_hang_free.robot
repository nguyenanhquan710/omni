*** Settings ***
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api_hang_hoa.robot
Resource      ../../../Api/Mobile/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api_don_hang.robot
Resource      ../../../Api/Mobile/api_nhap_hang.robot
Resource      ../../../Api/Mobile/api_nha_cung_cap.robot
Resource      ../../../Common/Lib/common_keywords.robot
*** Variables ***

*** Test Cases ***
chọn hàng hóa có đon vị tính từ màn lọc theo tên hàng + Sửa thông tin hàng hóa trên phiếu nhập + thêm mới NCC chưa có + chưa thanh toán
    [Tags]     KOL-12471     api    system    mobile     free
    Kiểm tra nhà cung cấp đã được tạo    Nhà CC Auto 001
    Kiểm tra hàng hóa đơn vị tính + phân loại đã được tạo     hàng đơn vị tính 1       auto_test
    #Chọn hàng hóa có đơn vị tính vào phiếu nhập => Màn chi tiết phiếu nhập hiển thị hàng hóa đã chọn
    Lấy tồn kho hàng hóa         hàng đơn vị tính 1     ton_kho_1
    Tạo Phiếu nhập hàng mới               hàng đơn vị tính 1      36     8899      Nhà CC Auto 001
    # Kiểm tra số lượng tồn kho của hàng hóa đã nhập
    Lấy tồn kho hàng hóa         hàng đơn vị tính 1     ton_kho_2
    Kiểm tra hàng hóa đã thay đổi tồn đúng sau nhập hàng    ${ton_kho_1}    ${ton_kho_2}    36

[Phiếu nhập - View] Xem danh sách phiếu nhập hàng mặc định
    [Tags]     KOL-12464    api    system    mobile     free
    Lấy thông tin màn hình đơn nhập hàng

[Phiếu nhập - Delete] Phiếu nhập có trạng thái đã nhập hàng
    [Tags]     KOL-12475     api    system    mobile     free
    Tạo Phiếu nhập hàng mới             hàng đơn vị tính 1      36     8899      Nhà CC Auto 001
    Lấy thông tin phiếu hàng vừa tạo
    Xóa phiếu nhập hàng     ${id_phieu_nh_hang}



*** Keywords ***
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
    should not be equal as strings     ${check}    ${sl_nhap_hang}

Lấy tồn kho hàng hóa
    [Arguments]     ${ten_hh}    ${set_ton_kho}=ton_kho
    ${ton_kho}    Lấy thông tin tồn kho hh KV    ${ten_hh}
    set test variable     ${${set_ton_kho}}    ${ton_kho}

Lấy Bearer token
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    set suite variable    ${bearer}     ${bearer}

Kiểm tra hàng hóa KV đã được tạo
    [Arguments]     ${ten_hang_hoa}    ${nhom_hang}    ${ma_hh}=auto    ${gia_von}=60000    ${gia_ban}=85000    ${ton_kho}=120
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if    '${id_hang_hoa}'=='0'    Tạo hàng hóa trên app    ${ten_hang_hoa}    ${nhom_hang}    ${ma_hh}=auto    ${gia_von}=60000    ${gia_ban}=85000    ${ton_kho}=120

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