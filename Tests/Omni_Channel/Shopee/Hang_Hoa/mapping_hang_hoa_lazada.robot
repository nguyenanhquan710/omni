*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Web/KiotViet/Hang_Hoa/hang_hoa_danh_muc.robot
Resource

Suite Setup        Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
Suite Teardown     Close all browsers

*** Variables ***
${ten_kenh_ban}    Lazada
${ten_shop_1}    QUẦN ÁO BABY
${ten_shop_2}    KiotViet
*** Test Cases ***
Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Tags]      LZDMAPP    LZDMAPPHH1
    Đi đến 'Thiết lập cửa hàng'
    Bật tự động liên kết hàng hoá khi trùng SKU    ${ten_kenh_ban}    ${ten_shop_1}
#    lấy ra 1 sản phẩm trên sàn chưa có liên kết với KV
    ${ten_san_pham_tren_san}    ${ma_sku}    Lấy Danh sách tên và Sku hàng hoá Chưa liên kết trên sàn TMDT    ${ten_kenh_ban}    ${ten_shop_1}
    Đi đến 'Hàng hoa danh mục'
    wait until page finish loading
    #{lấy ra 1 sản phẩm trên KV, chưa liên kết với hàng hoá trên sàn}
    ${list_ten_hang_hoa_KV}    ${list_ma_hang_hoa_KV}    Danh sách hàng hoá theo điều kiện trên trang danh mục    Không liên kết kênh bán
    tìm kiếm hàng hoá trên trang danh mục hàng hoá     ${list_ten_hang_hoa_KV}[0]
    #đổi mã hàng trùng với SKU
    Đổi mã hàng hoá KV     ${list_ten_hang_hoa_KV}[0]    ${ma_sku}[0]
    kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết    ${ten_san_pham_tren_san}[0]    ${list_ten_hang_hoa_KV}[0]
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá     ${ten_shop_1}    ${ten_san_pham_tren_san}[0]    ${list_ten_hang_hoa_KV}[0]
    [Teardown]    xoá liên kết hàng hoá và tắt tự động mapping hàng hoá      ${ten_san_pham_tren_san}[0]    ${list_ten_hang_hoa_KV}[0]      ${list_ma_hang_hoa_KV}[0]






test
    [Tags]    abc
    Đi đến 'Hàng hoa danh mục'
    tìm kiếm hàng hoá trên trang danh mục hàng hoá    inventoryCase2 Son môi xinh xắn
    Đổi mã hàng hoá KV   inventoryCase2 Son môi xinh xắn    !@#dghj
    Đi đến 'Hàng hoa danh mục'
    tìm kiếm hàng hoá trên trang danh mục hàng hoá    inventoryCase2 Son môi xinh xắn
    Đổi mã hàng hoá KV   inventoryCase2 Son môi xinh xắn    !@#dghj45
*** Keywords ***
xoá liên kết hàng hoá và tắt tự động mapping hàng hoá
    [Arguments]     ${ten_san_pham_tren_san}     ${ten_san_pham_tren_KV}    ${ma_hang_hoa_KV}
    Đi đến 'Thiết lập cửa hàng'
    Tắt tự động liên kết hàng hoá khi trùng SKU    ${ten_kenh_ban}    ${ten_shop_1}
    xoá hàng hoá liên kết trên sàn và KV    ${ten_kenh_ban}    ${ten_shop_1}    ${ten_san_pham_tren_san}
    Đi đến 'Hàng hoa danh mục'
    wait until page finish loading
    tìm kiếm hàng hoá trên trang danh mục hàng hoá    ${ten_san_pham_tren_KV}
    Đổi mã hàng hoá KV    ${ten_san_pham_tren_KV}    ${ma_hang_hoa_KV}


Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá
    [Arguments]    ${ten_shop}    ${ten_san_pham_tren_san}    ${ten_san_pham_KV}
    Đi đến 'Hàng hoa danh mục'
    wait until page finish loading
    tìm kiếm hàng hoá trên trang danh mục hàng hoá     ${ten_san_pham_KV}
    ${sp_lien_ket}    thông tin liên kết kênh bán trên trang danh mục hàng hoá    ${ten_kenh_ban}
    should contains    ${sp_lien_ket}    ${ten_shop}    ${ten_san_pham_tren_san}

kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_KV}
    FOR   ${i}   IN RANGE    0    4
        Đi đến 'Thiết lập cửa hàng'
        ${results}    tìm kiếm hàng hoá trên sàn TMDT    ${ten_kenh_ban}    ${ten_shop_1}    ${ten_san_pham_tren_san}
        ${check}   run keyword and return status    should contains    ${results}     ${ten_san_pham_KV}
        exit for loop if    '${check}'=='True'
        Đóng menu danh sách hàng liên kết
        sleep    15s
        run keyword if    '${i}'=='3'   return
    END

