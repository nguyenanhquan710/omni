*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../API/api_lazada.robot

Test Setup         Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
Suite Teardown     Close all browsers
Test Teardown      Close browser

*** Test Cases ***
[Lazada] Đồng bộ tồn kho trên Lazada
    [Tags]    lazada    inventoryCase1    smoke     live    dev
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ số lượng bán
    Tùy chỉnh cấu hình đồng bộ số lượng bán                                 Tồn kho - Đặt hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${lazada_shop}
    Liên kết hàng hóa đầu tiên trên Lazada với hàng hóa trên kiotviet       AUTOinventoryCaseLazada  AUTOinventoryCaseLazada
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOinventoryCaseLazada
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho
    Tính giá trị tồn kho không bao gồm hàng đẵ đặt                          AUTOinventoryCaseLazada
    Kiểm tra đồng bộ tồn kho trên Lazada thông qua API

[Lazada] Đồng bộ giá bán trên Lazada
    [Tags]    lazada    TLGBcase1     smoke    live      dev
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      Bảng giá chung
    Tùy chỉnh cấu hình bảng giá khuyến mãi                                  Bảng giá chung
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${lazada_shop}
    Liên kết hàng hóa đầu tiên trên lazada với hàng hóa trên kiotviet       AUTOTLGBcaseLazada  AUTOTLGBcaseLazada
    Chọn danh sách hàng liên kết theo tên shop                              ${lazada_shop}
    Liên kết hàng hóa thứ 2 trên lazada với hàng hóa trên kiotviet          AUTOinventoryCaseLazada  AUTOinventoryCaseLazada
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOTLGBcaseLazada
    Chọn cập nhật hàng hóa
    Thay đổi giá bán tăng
#    Đi đến 'Danh mục'
#    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOinventoryCaseLazada
#    Chọn cập nhật hàng hóa
#    Thay đổi giá bán giảm
    Kiểm tra đồng bộ giá trên Lazada thông qua API

*** Keywords ***
Xóa liên kết 1 hàng hóa của kiotviet với tất cả hàng hóa trên sàn
    [Arguments]    ${ten_hang_hoa_kv}
    Tìm kiếm hàng hóa trên kiotviet                                         ${ten_hang_hoa_kv}
    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    Đóng menu danh sách hàng liên kết

Liên kết hàng hóa đầu tiên trên Lazada với hàng hóa trên kiotviet
    [Arguments]    ${hang_lazada}   ${hang_kv}
    Tìm kiếm hàng hóa trên sàn  ${hang_lazada}
    ${ten_hang_hoa}             Lấy tên hàng hóa đầu tiên
    ${id_hang_hoa}              Lấy id hàng hóa đầu tiên
    ${seller_sku_hang_hoa}      Lấy seller SKU hàng hóa đầu tiên
    set test variable    ${ten_hang_hoa}          ${ten_hang_hoa}
    set test variable    ${id_hang_hoa}           ${id_hang_hoa}
    set test variable    ${seller_sku_hang_hoa}   ${seller_sku_hang_hoa}
    Liên kết hàng hóa với sản phẩm trên kiotviet     ${ten_hang_hoa}     ${hang_kv}
    Đóng menu danh sách hàng liên kết

Liên kết hàng hóa thứ 2 trên Lazada với hàng hóa trên kiotviet
    [Arguments]    ${hang_lazada}   ${hang_kv}
    Tìm kiếm hàng hóa trên sàn  ${hang_lazada}
    ${ten_hang_hoa}             Lấy tên hàng hóa đầu tiên
    ${id_hang_hoa}              Lấy id hàng hóa đầu tiên
    ${seller_sku_hang_hoa}      Lấy seller SKU hàng hóa đầu tiên
    set test variable           ${ten_hang_hoa_2}   ${ten_hang_hoa}
    set test variable           ${id_hang_hoa_2}   ${id_hang_hoa}
    set test variable           ${seller_sku_hang_hoa_2}   ${seller_sku_hang_hoa}
    Liên kết hàng hóa với sản phẩm trên kiotviet     ${ten_hang_hoa_2}     ${hang_kv}
    Đóng menu danh sách hàng liên kết

Thay đổi giá trị tồn kho
    ${so_luong}  Lấy giá trị tồn kho
    ${so_luong}    Evaluate    ${so_luong}+1
    set test variable   ${so_luong}     ${so_luong}
    Nhập giá trị tồn kho    ${so_luong}
    Lưu thay đổi hàng hóa

Thay đổi giá bán tăng
    ${gia_ban}  Lấy giá bán
    ${gia_ban}  replace string    ${gia_ban}    ,   ${EMPTY}
    ${gia_ban}    Evaluate    ${gia_ban}+1000
    set test variable    ${gia_ban_tang}     ${gia_ban}
    Nhập giá bán    ${gia_ban_tang}
    Lưu thay đổi hàng hóa

Thay đổi giá bán giảm
    ${gia_ban}  Lấy giá bán
    ${gia_ban}  replace string    ${gia_ban}    ,   ${EMPTY}
    ${gia_ban}    Evaluate    ${gia_ban}-1
    set test variable    ${gia_ban_giam}     ${gia_ban}
    Nhập giá bán    ${gia_ban_giam}
    Lưu thay đổi hàng hóa

Tính giá trị tồn kho không bao gồm hàng đẵ đặt
    [Arguments]    ${hang_kv}
    ${so_luong_KH_dat}  Lấy giá trị hàng hóa KH đặt     ${hang_kv}
    ${so_luong}   Evaluate    ${so_luong}-${so_luong_KH_dat}
    run keyword if    ${so_luong}<0   evaluate    ${so_luong}   0
    set test variable   ${so_luong}     ${so_luong}

Kiểm tra đồng bộ tồn kho trên Lazada thông qua API
    FOR     ${i}    IN RANGE    10
        ${response}     Get item information via Lazada api     ${id_hang_hoa}      ${seller_sku_hang_hoa}
        log    ${response.json()}
        ${result}    ${return}  run keyword and ignore error    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}   ${so_luong}
        exit for loop if    '${result}'=='PASS'
        run keyword if    ${i}==9   should be equal as numbers    ${response.json()['data']['skus'][0]['quantity']}   ${so_luong}
        sleep   10s
    END

Kiểm tra đồng bộ giá trên Lazada thông qua API
    FOR     ${i}    IN RANGE    10
        ${response}     Get item information via lazada api     ${id_hang_hoa}      ${seller_sku_hang_hoa}
        ${result}    ${return}  run keyword and ignore error    should be equal as numbers     ${response.json()['data']['skus'][0]['price']}  ${gia_ban_tang}
        exit for loop if    '${result}'=='PASS'
        run keyword if    ${i}==9   should be equal as numbers  ${response.json()['data']['skus'][0]['price']}  ${gia_ban_tang}
        sleep   10s
    END
#    FOR     ${i}    IN RANGE    10
#        ${response2}     Get item information via Lazada api     ${id_hang_hoa_2}   ${seller_sku_hang_hoa_2}
#        ${result2}  ${return}   run keyword and ignore error    should be equal as numbers     ${response2.json()['data']['skus'][0]['price']}  ${gia_ban_giam}
#        exit for loop if    '${result2}'=='PASS'
#        run keyword if    ${i}==9   should be equal as numbers   ${response2.json()['data']['skus'][0]['price']}  ${gia_ban_giam}
#        sleep   10s
#    END

