*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../API/api_shopee.robot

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
    Liên kết 1 hàng hóa trên shopee với hàng hóa trên kiotviet
    Đi đến 'Hàng hoa danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá      Yomost cam 180ml
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho
    Tính giá trị tồn kho không bao gồm hàng đẵ đặt
    Kiểm tra đồng bộ tồn kho trên Shopee thông qua API

Đồng bộ giá bán trên shopee
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT            Shopee
    Mở menu cập nhật kết nối sàn giao dịch              kiotviet_test2021
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                  Bảng giá chung
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop          kiotviet_test2021
    Liên kết 1 hàng hóa trên shopee với hàng hóa trên kiotviet
    Đi đến 'Hàng hoa danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá      Yomost cam 180ml
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho
    Tính giá trị tồn kho không bao gồm hàng đẵ đặt
    Kiểm tra đồng bộ tồn kho trên Shopee thông qua API

*** Keywords ***
Liên kết 1 hàng hóa trên shopee với hàng hóa trên kiotviet
    sleep    1s
    ${ten_hang_hoa}     Lấy tên hàng hóa đầu tiên
    ${id_hang_hoa}      Lấy id hàng hóa đầu tiên
    set test variable    ${ten_hang_hoa}   ${ten_hang_hoa}
    set test variable    ${id_hang_hoa}   ${id_hang_hoa}
    Liên kết hàng hóa với sản phẩm trên kiotviet     ${ten_hang_hoa}     Yomost cam 180ml
    Đóng menu danh sách hàng liên kết

Thay đổi giá trị tồn kho
    ${so_luong}  Lấy giá trị tồn kho
    ${so_luong}    Evaluate    ${so_luong}+1
    set test variable   ${so_luong}     ${so_luong}
    Nhập giá trị tồn kho    ${so_luong}
    Lưu thay đổi hàng hóa

Tính giá trị tồn kho không bao gồm hàng đẵ đặt
    ${so_luong_KH_dat}  Lấy giá trị hàng hóa KH đặt     Yomost cam 180ml
    ${so_luong}   Evaluate    ${so_luong}-${so_luong_KH_dat}
    run keyword if    ${so_luong}<0   evaluate    ${so_luong}   0
    set test variable   ${so_luong}     ${so_luong}

Kiểm tra đồng bộ tồn kho trên Shopee thông qua API
    FOR     ${i}    IN RANGE    6
        ${none}    ${response}    run keyword and ignore error    Get item information via shopee api     ${id_hang_hoa}
        log    ${response}
        exit for loop if    ${response.json()['item']['stock']}==${so_luong}
        Sleep   10s
    END
    should be equal     ${response.json()['item']['stock']}  ${so_luong}

