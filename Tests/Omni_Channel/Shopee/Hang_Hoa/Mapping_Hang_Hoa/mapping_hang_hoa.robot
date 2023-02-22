*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../../Common/Lib/common_keywords.robot
Resource           ../../../../../Api/api_access.robot
Resource           ../../../../../Api/api_danhmuc_hanghoa.robot
Resource           ../../../../../Api/api_shopee.robot

Suite Setup        Get BearerToken as suite variable    admin
Test Setup         Log skip test condition

*** Variables ***
#case 1
${ten_sp_X_tren_san_1}                      SP Test 16 son kem lì m1
${ma_Sku_sp_X_tren_san_1}                   shopee100056xdf
${ten_sp_Y_tren_san_1}                      SP test 2 Chỉ nha khoa
${ma_Sku_sp_Y_tren_san_1}                   shopee10002l1
${ten_sp_Z_tren_KV_1}                       Auto mapping hh 1 vs n shoppe case 1
${ma_sp_Z_tren_KV_1}                        automaphhcase1vsN
#case 2
${ma_sku_sp_san_trung_3}                    shopee1vsnSKU1234
${ten_sp_A1_tren_san_2}                     Sp Test trùng SKU váy nữ số 1
${ten_sp_A2_tren_san_2}                     Sp Test trùng SKU váy nữ số 2222
${ten_sp_A3_tren_san_2}                     Sp Test trùng SKU váy nữ số 3333
${ten_sp_B_tren_KV_2}                       Auto mapping hh 1 vs n shoppe case 235
${ma_sp_B_tren_KV_2}                        automaphhcase1vsNSKU1234
#${ten_san_pham_tren_KV_2}                   Auto mp 1 vs n shoppe 1 hàng khác sku
#${ma_san_pham_tren_KV_2}                    automaphh1vsn4shy2d
#case liên kết 1-n
${tab_lien_ket_kenh_ban}                    //span[text()="Liên kết kênh bán"]
${ten_sp_shopee_lk_1}                       Test_lien_ket_1
${ten_sp_shopee_lk_2}                       Test_lien_ket_2
${ten_sp_shopee_lk_3}                       Test_lien_ket_3
@{list_sp_shopee_lk}                        ${ten_sp_shopee_lk_1}          ${ten_sp_shopee_lk_2}           ${ten_sp_shopee_lk_3}
${xpath_verify_test_lien_ket_1}             //td[contains(text(),'Test_lien_ket_1')]
${xpath_verify_test_lien_ket_2}             //td[contains(text(),'Test_lien_ket_2')]
${xpath_verify_test_lien_ket_3}             //td[contains(text(),'Test_lien_ket_3')]
${checkbox_kenh_ban_lien_ket_shopee}        //label/span[text()=' ${shopee_shop}']
${link_chua_lien_ket_hang_shopee}           //p[@class='kv-title-channelType kv-Shopee ng-scope']/following-sibling::div[@class='k-grid-content k-auto-scrollable ng-scope']//i[text()='Chưa liên kết hàng.']
${chon_hang_lien_ket_shopee}                (//span[@class='btn btn-create-new ng-scope']/preceding-sibling::span)[last()]
${input_chon_hang_lien_ket_shopee}          //input[@placeholder='Tìm hàng hóa theo ID, mã hàng hoặc tên hàng']
${button_them_lien_ket}                     //i[@class='fas fa-plus']
#case sống chết
${ten_san_pham_tren_san_case1}              auto mapping hang hoa case 1 Sữa 887670
${ma_Sku_san_pham_tren_san_case1}           SP00909887670
${ten_san_pham_tren_KV_case1}               SP00909887670
${ma_san_pham_tren_KV_case1}                automaphhcase1_shopee
#case system
${ten_sp_tren_san_2}                        SP Test 1 vs n Khăn ướt bb
${SKU_sp_tren_san_2}                        AUTOShopeeMapping
${ten_sp_tren_KV_2}                         AUTO Systemshopee mapping hh case 2
${ma_sp_tren_KV_2}                          Systemshopee478s4

*** Test Cases ***
hdjdkdk
    Open browser url      https://www.facebook.com/   chrome
    wait element and input text      //*[@id="email"]      	toantest000@gmail.com
    wait element and input text      //*[@id="pass"]      		abc@123456
    wait element and click    //button[@name="login"]

[Shopee] Liên kết sản phẩm Y tới sản phẩm X đã có liên kết hh với KV
    [Documentation]    1: Hàng X trên sàn có mã hàng "123" đã liên kết tới sản phẩm "Z -SKU 345" trên kv.
                ...    2: Sản phẩm trên sàn"Y - sku 223" chưa có liên kết tới KV -> Thêm liên kết giữa Hàng Y tới sản phẩm Z trên kv
                ...    Expect: 1: Hệ thống xử lý tự động lưu lại liên kết
                ...    2: Hiển thị thông tin gồm: Tên hàng - Thuộc tính (ĐVT), Mã hàng, Giá bán, Tồn, KH đặt, Đặt NCC.
    [Tags]    omni        KOL-2051   shopee    live   dev    system   mapping
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    # case không tự động mapping
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_sp_Z_tren_KV_1}
    Đổi mã hàng hoá KV                                                          ${ten_sp_Z_tren_KV_1}         ${ma_sp_Z_tren_KV_1}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Tắt tính năng tự động liên kết hàng trùng mã hàng - sku
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra đã tồn tại liên kết hàng hoá giữa Sp trên sàn và KV                ${ten_sp_Z_tren_KV_1}    ${ten_sp_X_tren_san_1}
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                      ${ten_sp_Y_tren_san_1}
    Chọn danh sách hàng liên kết theo tên shop                                  ${shopee_shop}
    Tìm kiếm hàng hóa trên sàn                                                  ${ten_sp_Y_tren_san_1}
    Liên kết hàng hóa với sản phẩm trên kiotviet                                ${ten_sp_Y_tren_san_1}    ${ten_sp_Z_tren_KV_1}
    Kiểm tra liên kết hàng hoá giữa sản phẩm trên sàn và KV                     ${ten_sp_Z_tren_KV_1}     ${ma_sp_Z_tren_KV_1}
                                                                                ...    Giá: 20,000 - Tồn: 999
    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    Đóng menu danh sách hàng liên kết
    #case 2: tự động mapping
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Bật tính năng tự động liên kết hàng hoá khi trùng SKU
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Đi đến 'danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_sp_Z_tren_KV_1}
    # Đổi mã hh Z trùng vs Y để tự động mapping hh Z -Y
    Đổi mã hàng hoá KV                                                          ${ten_sp_Z_tren_KV_1}       ${ma_Sku_sp_Y_tren_san_1}
    Đi đến 'Thiết lập cửa hàng'
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết             ${ten_sp_Y_tren_san_1}      ${ten_sp_Z_tren_KV_1}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_sp_Z_tren_KV_1}
    Click liên kết kênh bán
    Kiểm tra thông tin liên kết kênh bán                                        ${ten_sp_Y_tren_san_1}      ${ten_sp_X_tren_san_1}
    [Teardown]    Teardown xoá liên kết hàng hoá khi trùng SKU    ${ten_sp_Y_tren_san_1}    ${ten_sp_Z_tren_KV_1}    ${ma_sp_Z_tren_KV_1}

[Shopee] Liên kết 3 sản phẩm có SKU trùng với mã hàng KV
    [Documentation]    1: 1: Tắt tự động mapping nếu trùng SKU, Trong ds hàng liên kết có 3 sp có SKU trùng với mã hàng trên KV
                ...
                ...    Expect: 1: 1: Hệ thống không tự động mapping những sản phẩm trên sàn có SKU trùng mã hàng trên KV .
    [Tags]    omni        KOL-2052   shopee    live   dev    system    mapping
    [Setup]     run keyword and ignore error     Delete product thr API      ${ma_sku_sp_san_trung_3}
    Kiểm tra hàng hóa KV đã được tạo                ${ma_sp_B_tren_KV_2}    ${ten_sp_B_tren_KV_2}
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    #case 1: tắt tự động liên kết k
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_sp_B_tren_KV_2}
    Đổi mã hàng hoá KV                                                          ${ten_sp_B_tren_KV_2}         ${ma_sp_B_tren_KV_2}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Tắt tính năng tự động liên kết hàng trùng mã hàng - sku
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                      ${ten_sp_A1_tren_san_2}    ${ten_sp_A2_tren_san_2}    ${ten_sp_A3_tren_san_2}
    Đi đến 'danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_sp_B_tren_KV_2}
    Đổi mã hàng hoá KV                                                          ${ten_sp_B_tren_KV_2}       ${ma_sku_sp_san_trung_3}
    Đi đến 'Thiết lập cửa hàng'
    Tìm kiếm hàng hoá trên sàn TMDT                                             Shopee    ${shopee_shop}    ${ma_sku_sp_san_trung_3}
    Kiểm tra không tồn tại liên kết hàng hoá giữa sản phẩm trên sàn và KV       ${ten_sp_B_tren_KV_2}
    Đóng menu danh sách hàng liên kết
    #case 2: Bật tự động mapping => tự động liên kết hh với 3 sản phẩm
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Bật tính năng tự động liên kết hàng hoá khi trùng SKU
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết             ${ten_sp_A1_tren_san_2}     ${ten_sp_B_tren_KV_2}
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết             ${ten_sp_A2_tren_san_2}     ${ten_sp_B_tren_KV_2}
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết             ${ten_sp_A3_tren_san_2}     ${ten_sp_B_tren_KV_2}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_sp_B_tren_KV_2}
    Click liên kết kênh bán
    Kiểm tra thông tin liên kết kênh bán                                        ${ma_sku_sp_san_trung_3}      ${ten_sp_A1_tren_san_2}    ${ten_sp_A2_tren_san_2}    ${ten_sp_A3_tren_san_2}
    [Teardown]      close all browsers

[Shopee] Xoá hàng hoá trên KV có liên kết 1 - N với hàng hoá trên sàn
    [Documentation]    1: 1: Hàng A trên KV liên kết với 10 hàng trên sàn           2: Xóa hàng A trên KV
                ...     Do TC auto có hạn chỉ check liên kết 1 -3
                ...    1: Tự động ngắt kết nối giữa hàng A với tất cả các hàng trên sàn
    [Tags]    omni        KOL-2053   shopee    live   dev    system    mapping
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Tạo sản phẩm trên KV để xoá hàng hoá
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Tắt tính năng tự động liên kết hàng trùng mã hàng - sku
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                      ${ten_sp_A1_tren_san_2}    ${ten_sp_A2_tren_san_2}    ${ten_sp_A3_tren_san_2}
    Kiểm tra đã tồn tại liên kết hàng hoá giữa Sp trên sàn và KV                ${ten_sp_KV_cho_tc_xoa_hh}    ${ten_sp_A1_tren_san_2}    ${ten_sp_A2_tren_san_2}    ${ten_sp_A3_tren_san_2}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_sp_KV_cho_tc_xoa_hh}
    Click liên kết kênh bán
    Kiểm tra thông tin liên kết kênh bán                                        ${ma_sku_sp_san_trung_3}      ${ten_sp_A1_tren_san_2}    ${ten_sp_A2_tren_san_2}    ${ten_sp_A3_tren_san_2}
    Xoá hàng hoá KV qua API                                                     ${ma_hang_sp_KV_cho_tc_xoa_hh}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Chọn danh sách hàng liên kết theo tên shop                                  ${shopee_shop}
    Tìm kiếm hàng hóa trên sàn                                                  ${ma_sku_sp_san_trung_3}
    Kiểm tra không tồn tại liên kết hàng hoá giữa sản phẩm trên sàn và KV       ${ten_sp_KV_cho_tc_xoa_hh}
    [Teardown]    close all browsers

[Shopee] Liên kết 1-n giữa sản phẩm trên KV và hàng hóa trên sàn
    [Documentation]    Hàng A trên KV liên kết với 3 hàng hóa trên sàn
    [Tags]    omni     mapping    shopee     live   dev    KOL-2055
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}      ${account}       ${password}
    Tạo sản phẩm trên KV để liên kết 1-n với hh trên sàn
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn shopee và KV
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_sp_KV_de_lien_ket}
    Liên kết 1 sản phẩm trên KV với nhiều sản phẩm trên sàn shopee
    Verify liên kết 1-n trên tab Liên kết kênh bán                              ${ten_sp_KV_de_lien_ket}
    Xóa hàng hóa theo tên sản phẩm                                              ${ten_sp_KV_de_lien_ket}
    [Teardown]      close all browsers

[Shopee] Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Tags]    omni        KOL-1622   shopee    smoke    live   dev   mapping
    Đăng nhập quản lý trên Kiotviet                                     ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                            Shopee
    Mở menu cập nhật kết nối sàn giao dịch                              ${shopee_shop}
    Tắt tính năng tự động liên kết hàng trùng mã hàng - sku
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV              ${ten_san_pham_tren_san_case1}
    Mở menu cập nhật kết nối sàn giao dịch                              ${shopee_shop}
    Bật tính năng tự động liên kết hàng hoá khi trùng SKU
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên KV                                           ${ten_san_pham_tren_KV_case1}
    #đổi mã hàng trùng với SKU
    Đổi mã hàng hoá KV                                                  ${ten_san_pham_tren_KV_case1}     ${ma_Sku_san_pham_tren_san_case1}
    Đi đến 'Thiết lập cửa hàng'
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết     ${ten_san_pham_tren_san_case1}    ${ten_san_pham_tren_KV_case1}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                      ${ten_san_pham_tren_KV_case1}
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá       ${shopee_shop}    ${ten_san_pham_tren_san_case1}
    [Teardown]    run keywords    Log skip test condition    AND    close all browsers

[Shopee] Xoá hàng hoá KV có liên kết với sàn TMĐT
    [Documentation]
    [Tags]    omni   KOL-2048   shopee    system    live   dev  mapping
    Đăng nhập quản lý trên Kiotviet                                     ${web_url}                              ${account}          ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                            Shopee
    Mở menu cập nhật kết nối sàn giao dịch                              ${shopee_shop}
    Bật tính năng tự động liên kết hàng hoá khi trùng SKU
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV              ${ten_sp_tren_san_2}
    Tạo hàng hoá KV trên trang Danh mục qua API                         ${SKU_sp_tren_san_2}                    HH shopee này để xoá        auto_test    20000    10000    999
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết     ${ten_sp_tren_san_2}                    HH shopee này để xoá
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                      ${SKU_sp_tren_san_2}
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá       ${shopee_shop}                          ${ten_sp_tren_san_2}
    [Teardown]    run keywords    Log skip test condition               AND    Xoá hàng hoá KV qua API          ${SKU_sp_tren_san_2}
    ...    AND    close all browsers

[Shopee] Mapping hàng hoá không trùng SKU tại tab liên kết kênh bán
    [Tags]    omni    KOL-2049   shopee    system    live   dev    mapping
    [Setup]    Đăng nhập quản lý trên Kiotviet                               ${web_url}              ${account}          ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                  ${ten_sp_tren_san_2}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          ${ten_sp_tren_KV_2}
    Click liên kết kênh bán
    Mở popup liên kết hàng KV lên Tiki, Lazada, Shopee, Sendo               ${shopee_shop}
    Lọc tên shop trên popup kết hàng KV lên Tiki, Lazada, Shopee, Sendo                             ${shopee_shop}
    Liên kết hàng KV lên sàn Tiki, Lazada, Shopee, Sendo                    ${ten_sp_tren_KV_2}     ${ten_sp_tren_san_2}
    Kiểm tra kết quả liên kết hàng hoá từ hh KV lên sàn                     ${ten_sp_tren_san_2}    ${SKU_sp_tren_san_2}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết         ${ten_sp_tren_san_2}    ${ten_sp_tren_KV_2}
    [Teardown]    run keywords    Xoá hàng hoá liên kết trên sàn và KV      Shopee                  ${shopee_shop}      ${ten_sp_tren_san_2}
    ...    AND    close all browsers

[Shopee] Thêm hàng hoá trên popup Danh sách hàng liên kết
    [Tags]    omni    KOL-2050   shopee    system    live   dev    mapping
    Đăng nhập quản lý trên Kiotviet                                     ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV              ${ten_sp_tren_san_2}
    Chọn danh sách hàng liên kết theo tên shop                          ${shopee_shop}
    Tìm kiếm hàng hóa trên sàn                                          ${ten_sp_tren_san_2}
    Click button thêm hàng KV tại danh sách liên kết
    Thêm hàng hoá KV mới tại danh sách liên kết                         ten_hh_KV=${ten_sp_tren_san_2}_KV
    Kiểm tra liên kết hh trên Danh sách hàng liên kết                   ${ten_sp_tren_san_2}     ${ten_sp_tren_san_2}_KV
    Đóng menu danh sách hàng liên kết
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                      ${ten_sp_tren_san_2}_KV
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá       ${shopee_shop}    ${ten_sp_tren_san_2}
    [Teardown]      run keywords     Xoá hàng hoá KV qua API            ${SKU_sp_tren_san_2}    AND    close all browsers

[Shopee] Tạo sản phẩm trên sàn có SKU trùng với mã hàng KV
    [Documentation]      Tạo sản phẩm trên sàn shopee Platform SANDBOX    => Fail chưa fix được, Fix khó
    [Tags]    omni    KOL-xsa   #shopee    #system    dev    #important  skip
    [Setup]    Đăng nhập quản lý trên Kiotviet                          ${web_url}              ${account}          ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                            Shopee
    Mở menu cập nhật kết nối sàn giao dịch                              ${shopee_shop}
    Bật tính năng tự động liên kết hàng hoá khi trùng SKU
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Tạo sản phẩm trên sàn shopee Platform SANDBOX                       case 4 test trung sku shopee KV    ${ma_sp_tren_KV_2}     100000    5
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết     case 4 test trung sku shopee KV    ${ten_sp_tren_KV_2}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                      ${ten_sp_tren_KV_2}
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá       ${shopee_shop}    case 4 test trung sku shopee KV
    [Teardown]    run keywords    Xoá sản phẩm trên sàn shopee Platform SANDBOX         ${shopee_shop}    ${ma_sp_tren_KV_2}
                    ...    AND    close all browsers
*** Keywords ***
Kiểm tra kết quả liên kết hàng hoá từ hh KV lên sàn
    [Arguments]    @{check_list}
    ${ket_qua}    Lấy danh sách hh ở popup liên kết hàng KV lên Tiki, Lazada, Shopee, Sendo
    should contains    ${ket_qua}    @{check_list}
    Đóng popup liên kết hàng KV lên Tiki, Lazada, Shopee, Sendo

Kiểm tra liên kết hh trên Danh sách hàng liên kết
    [Arguments]     @{check_list}
    ${check}    Lấy danh sách hàng trên Sàn TMDT
    should contains      ${check}     @{check_list}

Tạo sản phẩm trên KV để xoá hàng hoá
    run keyword and ignore error       Xoá hàng hoá KV qua API      sp1vsnAutoShopee
    Tạo hàng hoá KV trên trang Danh mục qua API     sp1vsnAutoShopee    Shopee sản phẩm này để xoá    auto_test    20000          10000           999
    set test variable     ${ten_sp_KV_cho_tc_xoa_hh}            Shopee sản phẩm này để xoá
    set test variable     ${ma_hang_sp_KV_cho_tc_xoa_hh}        sp1vsnAutoShopee

Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn shopee và KV
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                      ${ten_sp_shopee_lk_1}
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                      ${ten_sp_shopee_lk_2}
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                      ${ten_sp_shopee_lk_3}

Tạo sản phẩm trên KV để liên kết 1-n với hh trên sàn
    ${rand_str}     generate random string    10
    ${rand_num}     generate random string    8         [NUMBERS]
    set test variable     ${ui_product_code}     ${rand_num}
    ${ten_sp}             catenate     AUTO_NAME_${rand_str}
    Tạo hàng hoá KV trên trang Danh mục qua API    ${ui_product_code}    ${ten_sp}    auto_test    10000    1000    10
    set test variable          ${ten_sp_KV_de_lien_ket}       ${ten_sp}

Verify liên kết 1-n trên tab Liên kết kênh bán
    [Arguments]    ${ten_hang_hoa}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá          ${ten_hang_hoa}
    Wait Element And Click              ${tab_lien_ket_kenh_ban}
    page should contain element         ${xpath_verify_test_lien_ket_1}
    page should contain element         ${xpath_verify_test_lien_ket_2}
    page should contain element         ${xpath_verify_test_lien_ket_3}

Liên kết tay sau khi tìm kiếm sản phẩm trên sàn với sản phẩm KV
    [Arguments]     ${ten_san_pham_kv}
    Wait Element And Click    ${textbox_chon_hang_lien_ket}
    wait element and input text    ${input_chon_hang_lien_ket}    ${ten_san_pham_kv}
    wait until page finish loading
    press keys    ${input_chon_hang_lien_ket}    ENTER
    wait until page finish loading

Liên kết 1 sản phẩm trên KV với nhiều sản phẩm trên sàn
    [Arguments]    ${ten_san_pham_KV}
    FOR    ${i}     IN         @{list_sp_shopee_lk}
        Chọn danh sách hàng liên kết theo tên shop                                  ${shopee_shop}
        Tìm kiếm hàng hóa trên sàn     ${i}
        Liên kết tay sau khi tìm kiếm sản phẩm trên sàn với sản phẩm KV         ${ten_san_pham_KV}
        Đóng menu danh sách hàng liên kết
    END

Liên kết 1 sản phẩm trên KV với nhiều sản phẩm trên sàn shopee
    Wait Element And Click    ${tab_lien_ket_kenh_ban}
    Wait Element And Click    ${link_chua_lien_ket_hang_shopee}
    Wait Element And Click    ${checkbox_kenh_ban_lien_ket_shopee}
    FOR     ${i}     IN        @{list_sp_shopee_lk}
        Wait Element And Click        ${chon_hang_lien_ket_shopee}
        wait element and input text    ${input_chon_hang_lien_ket_shopee}     ${i}
        wait until page finish loading
        Press Keys     ${input_chon_hang_lien_ket_shopee}    ENTER
        wait until page finish loading
        Wait Element And Click    ${button_them_lien_ket}
    END

Teardown xoá liên kết hàng hoá khi trùng SKU
    [Arguments]    ${ten_sp_tren_san}    ${ten_sp_tren_KV}         ${ma_Sku_sp_tren_san}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Tắt tính năng tự động liên kết hàng trùng mã hàng - sku
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                                  ${shopee_shop}
    Tìm kiếm hàng hóa trên sàn                                                  ${ten_sp_tren_san}
    run keyword and ignore error                                                Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    Đóng menu danh sách hàng liên kết
    close all browsers

Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_KV}
    FOR   ${i}   IN RANGE    ${retry}
        ${results}    Tìm kiếm hàng hoá trên sàn TMDT    Shopee    ${shopee_shop}    ${ten_san_pham_tren_san}
        ${check}   run keyword and return status    should contains    ${results}     ${ten_san_pham_KV}
        Đóng menu danh sách hàng liên kết
        exit for loop if    '${check}'=='True'
        sleep    ${retry_interval}
    END
    run keyword if    '${check}'=='False'    Fail    Hàng hoá trên sàn chưa liên kết với hàng hoá KiotViet

Kiểm tra không tồn tại liên kết hàng hoá giữa sản phẩm trên sàn và KV
    [Arguments]     ${check_msg}
    ${ket_qua}    Lấy danh sách hàng trên Sàn TMDT
    should not contain    ${ket_qua}    ${check_msg}

Kiểm tra liên kết hàng hoá giữa sản phẩm trên sàn và KV
    [Arguments]     @{check_list}
    ${ket_qua}    Lấy danh sách hàng trên Sàn TMDT
    should contains    ${ket_qua}    @{check_list}

Kiểm tra đã tồn tại liên kết hàng hoá giữa Sp trên sàn và KV
    [Arguments]     ${ten_sp_tren_KV}    @{ten_sp_tren_san}
    ${lenght}    get length    ${ten_sp_tren_san}
    FOR    ${i}    IN RANGE    ${lenght}
        Chọn danh sách hàng liên kết theo tên shop    ${shopee_shop}
        run keywords    input text    ${textbox_tim_kiem_tren_san}     ${ten_sp_tren_san}[${i}]    AND    Press Keys     ${textbox_tim_kiem_tren_san}    ENTER
        ${ket_qua}    Lấy danh sách hàng trên Sàn TMDT
        ${check}    run keyword and return status    should contain     ${ket_qua}    ${ten_sp_tren_KV}
        run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet      ${ten_sp_tren_san}    ${ten_sp_tren_KV}
        Đóng menu danh sách hàng liên kết
    END

Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV
    [Arguments]    @{list_ten_san_pham_tren_san}
    ${lenght}    get length    ${list_ten_san_pham_tren_san}
    FOR    ${i}    IN RANGE    ${lenght}
        Chọn danh sách hàng liên kết theo tên shop    ${shopee_shop}
        run keywords    input text    ${textbox_tim_kiem_tren_san}     ${list_ten_san_pham_tren_san}[${i}]    AND    Press Keys     ${textbox_tim_kiem_tren_san}    ENTER
        wait until element is visible    (//span[text()='${list_ten_san_pham_tren_san}[${i}]'])[1]
        ${ket_qua}    Lấy danh sách hàng trên Sàn TMDT
        ${check}    run keyword and return status    should contain     ${ket_qua}    Chọn hàng liên kết
        run keyword if     '${check}'=='False'    click element    ${button_huy_lien_ket_tren_thiet_lap}
        wait until page finish loading
        Đóng menu danh sách hàng liên kết
    END


Kiểm tra thông tin liên kết kênh bán
    [Arguments]    @{check_list}
    ${table_lien_ket_kenh_ban}    replace string using regexp    ${table_lien_ket_kenh_ban}     {}    Shopee
    ${results}    wait element and get text    ${table_lien_ket_kenh_ban}
    log    ${results}
    should contains    ${results}    @{check_list}

Tìm kiếm hàng hoá trên KV
    [Arguments]    ${ten_san_pham_tren_san}
    ${check}   run keyword and return status    Tìm kiếm hàng hoá trên trang danh mục hàng hoá     ${ten_san_pham_tren_san}
    run keyword if    '${check}'=='False'    Tạo hàng hoá KV trên trang Danh mục qua API     ${ma_san_pham_tren_KV_case1}    ${ten_san_pham_tren_KV_case1}     auto_test    20000    10000    999
    run keyword if    '${check}'=='False'    run keywords     reload page     AND    Tìm kiếm hàng hoá trên trang danh mục hàng hoá     ${ten_san_pham_tren_san}

Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá
    [Arguments]    ${ten_shop}    ${ten_san_pham_tren_san}
    ${sp_lien_ket}    thông tin liên kết kênh bán trên trang danh mục hàng hoá    Shopee
    should contains    ${sp_lien_ket}    ${ten_shop}    ${ten_san_pham_tren_san}