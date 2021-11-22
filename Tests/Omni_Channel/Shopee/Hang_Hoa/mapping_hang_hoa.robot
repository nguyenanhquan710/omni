*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Web/KiotViet/Hang_Hoa/thiet_lap_gia.robot

Suite Setup        Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
Suite Teardown     Close all browsers

*** Test Cases ***
Đồng bộ tồn kho trên shopee
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT            Shopee
    Mở menu cập nhật kết nối sàn giao dịch              kiotviet_test2021
    Bật tính năng đồng bộ số lượng bán
    Tùy chỉnh cấu hình đồng bộ số lượng bán             Tồn kho - Đặt hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop          kiotviet_test2021
    Chọn filter 'Chưa liên kết'
    Lấy danh sách hàng chưa liên kết với sàn TMDT trên thiết lập cửa hàng
    Tìm kiếm và liên kết 3 hàng hóa trên Shopee với hàng hóa trên Kiotviet

*** Keywords ***
Lấy danh sách hàng chưa liên kết với sàn TMDT trên thiết lập cửa hàng
    sleep    1s
    ${danh_sach_hang_chua_lien_ket}    Lấy danh sách hàng Kiotviet
    log    ${danh_sach_hang_chua_lien_ket}
    ${length}   get line count    ${danh_sach_hang_chua_lien_ket}
    @{list_ten_san_pham}    create list
    FOR    ${i}    IN RANGE    0    ${length}    3
        ${ten_san_pham}   get line    ${danh_sach_hang_chua_lien_ket}    ${i}
        append to list    ${list_ten_san_pham}    ${ten_san_pham}
        ${i+}    evaluate    ${i}+1
    END
    set test variable    ${list_sp_chua_lien_ket}   ${list_ten_san_pham}

Tìm kiếm và liên kết 3 hàng hóa trên Shopee với hàng hóa trên Kiotviet
    ${count}=  Get length   @{list_sp_chua_lien_ket}
    FOR    ${i}    IN RANGE    0    2

    END
#    ${list_sp_chua_lien_ket}[size]
