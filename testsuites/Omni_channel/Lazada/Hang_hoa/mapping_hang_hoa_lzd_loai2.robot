*** Settings ***
Suite Setup       Init Test Environment    ${env}    ${remote}    ${account}    ${headless_browser}
Test Setup        Before Test Quan ly
Test Teardown     After Test
Library           Selenium2Library
Resource          ../../../../core/Thiet_lap/thiet_lap_cuahang_list_action.robot
Resource          ../../../../core/Thiet_lap/thiet_lap_cuahang_list_page.robot
Resource          ../../../../core/API/api_thietlap.robot
Resource          ../../../../core/common_key.robot
Resource          ../../../../prepare/Hang_hoa/Sources/hanghoa.robot
Resource          ../../../../core/hang_hoa/hang_hoa_add_action.robot
Resource          ../../../../core/hang_hoa/hanghoa_list_search.robot
*** Variables ***

${URL}    https://autotmdt59910.kvpos.com:59923/man/#/DashBoard
${account}    admin
${pass}    123
${thiet_lap_cua_hang_LZD}    https://autotmdt59910.kvpos.com:59923/man/#/PosParameter#tab-product
${san_pham_page}    https://autotmdt59910.kvpos.com:59923/man/#/Products
${seller_SKU_l1}    123456    #GẤU BÔNG MINI
${ten_hang_map1}     gấu bông mini
${ten_hang_map2}     Hoa Tai Nữ Thiên Nga
${ten_hang_map3}    Đầm Baby Doll Cực Xinh
${seller_SKU_l3}    456789
${shop1}    QUẦN ÁO BABY
${shop2}    KiotViet
${seller_SKU_l2}    02468    #SHOP A Hoa Tai Nữ Thiên Nga, mã sku nhà bán: 02468    ->   SHOP B MẶT HÀNG: dao nhỏ: 02468, (SKU Seller: 02468)
${ma_hang_hoa_tc3}    abc13579    # == seller sku abc13579 trên sàn

*** Test Cases ***      tên mặt hàng          Seller SKU         Tên sp          Nhóm hàng   Giá bán     Giá vốn   Tồn    Mã hh lazada
Lien ket hh o Thiet lap
                        [Tags]         LZDMAPP    LZDMAPPHH1
                        [Template]    shop_tren_san_co_mot_sp_trung_sku_ma_hang
                        [Timeout]     3 minutes
                        VKAM - VI TEST                 LZDMAP       Test map lazada     Mỹ phẩm     122000      70000     30     DEN-BAN
*** Keywords ***
shop_tren_san_co_mot_sp_trung_sku_ma_hang
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Arguments]      ${ten_mat_hang}     ${seller_sku}
    Test Setup For Mapping HH Trung SKU L1
    #step 2: click Hàng Hoá -> chọn danh mục -> tìm kiếm sản phẩm test (Hoa Tai Nữ Thiên Nga) -> click vào sản phẩm
    reload page
    go to    ${san_pham_page}
    wait until element is enabled    ${search_mahang_tenHang}    timeout=10s
    sleep    3s
    tim kiem hang hoa tren trang danh muc    ${ten_hang_map1}
    # sua lai seller id sao cho ma hang trùng SKU
    wait until element is enabled and input text     ${sua_hh_ma_hang}    ${seller_SKU_l1}
    click element    ${edit_hh_save}
    wait until element is enabled    //strong[@class="ng-binding"][text()="${seller_SKU_l1}"]    timeout=1m
    #step 3: check "Liên kết kênh bán" kiểm tra "Hàng trên kênh bán" , có liên kết sản phẩm
    click element    ${hh_lien_ket_kenh_ban}
    run keywords    wait until element is enabled    ${lien_ket_kenh_ban_lazada}    AND    Sleep    2s
    ${sp_lien_ket}    get text    ${lien_ket_kenh_ban_lazada}
    should match regexp    ${sp_lien_ket}    QUẦN ÁO BABY 6397581985 - 123456 - GẤU BÔNG MINI
    #step 4, truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo  hàng A (trên sàn sku 02468) tự động liên kết với hàng B
    ${results2}    tim kiem danh sach hang lien ket    lazada    QUẦN ÁO BABY    ${seller_SKU_l1}
    should match regexp    ${results2}    gấu bông mini
    [Teardown]    Test Teardown For Mapping HH Trung SKU L1

Test Setup For Mapping HH Trung SKU L1
    [Documentation]
    ...    y/c: đăng nhập thành công autotmdt59910
    ...    Step 1: tại thiết lập cửa hàng LZD kiểm tra đã bật tự động mapping khi trùng SKU và mã hàng -> nếu chưa bật thì bật lại
    ...    Truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo không có hàng A nào liên kết với hàng trên KV
    ON tu dong lien ket hang hoa khi trung SKU LZD    ${tlch_quan_ao_bb_shop}
    #Tuy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo không có hàng A nào liên kết với hàng trên KV
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_l1}
    should contain    ${result_search}    Chọn hàng liên kết
Test Teardown For Mapping HH Trung SKU L1
    [Documentation]   trả lại trạng thái trước khi test
    ...    step 1: tắt tự động liên kết nếu trùng SKU
    ...    step 2: tại Danh mục hàng "xx " trên KV đổi lại tên thư mục sản phẩm ->
    ...    step 3: xoá liên kết sản phẩm với sàn
    ...    close all browser
    reload page
    OFF tu dong lien ket hang hoa khi trung sku lzd    ${tlch_quan_ao_bb_shop}
#    sua lai seller id sao cho ma hang KHÔNG trùng SKU
    go to    ${san_pham_page}
    wait until element is enabled    ${search_mahang_tenHang}    timeout=20
    sleep    3s
    tim kiem hang hoa tren trang danh muc    ${ten_hang_map1}
    # sua lai seller id sao cho ma hang trùng SKU
    wait until element is enabled and input text     ${sua_hh_ma_hang}    ABC135
    click element    ${edit_hh_save}
    wait until element is enabled    //strong[@class="ng-binding"][text()="ABC135"]    timeout=1m
    #xoá liên kết sản phẩm với sàn
    tim kiem danh sach hang lien ket    lazada    QUẦN ÁO BABY    ${seller_SKU_l1}
    wait until element is enabled and click element    ${delete_hang_lien_ket_btn}
    sleep    3s
Test Setup For Mapping HH Trung SKU L2
    [Documentation]
    ...    y/c: đăng nhập thành công autotmdt59910
    ...    Step 1: tại thiết lập cửa hàng LZD kiểm tra đã bật tự động mapping khi trùng SKU và mã hàng -> nếu chưa bật thì bật lại
    ...     Truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo không có hàng A trên shop A nào liên kết với hàng trên KV
    ON tu dong lien ket hang hoa khi trung SKU LZD    ${tlch_quan_ao_bb_shop}
    on tu dong lien ket hang hoa khi trung sku lzd    ${tlch_lzd_kiotviet_shop}
    #Truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo không có hàng A trên shop A nào liên kết với hàng trên KV
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_l2}
    should contain    ${result_search}    Chọn hàng liên kết
    reload page
    # #Truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo không có hàng B nào trên shop B liên kết với hàng trên KV
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop2}    ${seller_SKU_l2}
    should contain    ${result_search}    Chọn hàng liên kết

Test Teardown For Mapping HH Trung SKU L2
    [Documentation]    - tại Danh mục hàng " Hoa Tai Nữ Thiên Nga " trên KV đổi lại tên thư mục sản phẩm ->
    ...    - kiểm tra check "Liên kết kênh bán" kiểm tra "Hàng trên kênh bán" xoá liên kết sản phẩm nào với SHOP A +B
     reload page
    OFF tu dong lien ket hang hoa khi trung sku lzd    ${tlch_quan_ao_bb_shop}
    OFF tu dong lien ket hang hoa khi trung SKU LZD    ${tlch_lzd_kiotviet_shop}
#    sua lai seller id sao cho ma hang KHÔNG trùng SKU
    go to    ${san_pham_page}
    wait until element is enabled    ${search_mahang_tenHang}    timeout=20
    sleep    3s
    tim kiem hang hoa tren trang danh muc    ${ten_hang_map2}
    # sua lai seller id sao cho ma hang trùng SKU
    wait until element is enabled and input text     ${sua_hh_ma_hang}    ABC12345
    click element    ${edit_hh_save}
    wait until element is enabled    //strong[@class="ng-binding"][text()="ABC12345"]    timeout=1m
    #xoá liên kết sản phẩm với sàn SHOP A
    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_l2}
    wait until element is enabled and click element    ${delete_hang_lien_ket_btn}
    sleep    3s
    Selenium2Library.Reload Page
    #xoá liên kết sản phẩm với sàn SHOP B
    tim kiem danh sach hang lien ket    lazada    ${shop2}    ${seller_SKU_l2}
    wait until element is enabled and click element    ${delete_hang_lien_ket_btn}
    sleep    3s

Teardown lien ket san pham thuong khong trung SKU
    reload page
    OFF tu dong lien ket hang hoa khi trung sku lzd    ${tlch_quan_ao_bb_shop}
    #xoá liên kết sản phẩm với sàn
    tim kiem danh sach hang lien ket    lazada    QUẦN ÁO BABY    ${seller_SKU_l1}
    wait until element is enabled and click element    ${delete_hang_lien_ket_btn}
    sleep    3s