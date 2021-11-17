*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Web/KiotViet/Hang_Hoa/thiet_lap_gia.robot

Suite Setup        Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
Suite Teardown     Close all browsers

*** Test Cases ***
Thiết lập giá bán trên Kiotviet
    [Tags]    KV-1
    log    1
#    Đi đến 'Thiết lập cửa hàng'
#    Chọn tích hợp kênh bán theo tên sàn TMDT      Shopee
#    Chọn danh sách hàng liên kết theo tên shop    ${shopee_shop}
#    Chọn filter 'Đã liên kết'
#    Lấy danh sách hàng đã liên kết với sàn TMDT trên thiết lập cửa hàng
#    So sánh bảng giá với danh sách hàng đã liên kết

*** Keywords ***
Lấy danh sách hàng đã liên kết với sàn TMDT trên thiết lập cửa hàng
    sleep    1s
    ${danh_sach_hang}    Lấy danh sách hàng Kiotviet
    set test variable    ${danh_sach_hang}    ${danh_sach_hang}

So sánh bảng giá với danh sách hàng đã liên kết
    ${sp}    get regexp matches    ${danh_sach_hang}    \\n.*\\n(.*)\\n.*Giá:.(\\d+.*) - Tồn    1    2
    ${sp_count}    get length    ${sp}
    FOR    ${i}    IN RANGE    ${sp_count}
        Đi đến 'Thiết lập giá'
        Tìm kiếm hàng hóa    ${sp[${i}][0]}
        Chọn giá của hàng hóa   ${sp[${i}][0]}
        ${gia_moi_hang_hoa}    Lấy giá mới của hàng hóa
        ${gia_moi_hang_hoa}    should match regexp    ${gia_moi_hang_hoa}    \\d+.\\d+|\\d+
        should be true    '${gia_moi_hang_hoa}'=='${sp[${i}][1]}'
    END