*** Settings ***
Suite Setup        Login To AutoTMDT   ${URL}    ${account}    ${pass}
Suite Teardown     After Test
Library           Selenium2Library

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
*** Test Cases ***
shop_tren_san_co_mot_sp_trung_sku_ma_hang
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123
    [Tags]      LZDMAPP    LDZMAPPHH1
#    [Setup]    Test Setup For Mapping HH Trung SKU L1
    #Tuy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo không có hàng A nào liên kết với hàng trên KV
    go to      ${thiet_lap_cua_hang_LZD}
    wait until element is enabled and click element    ${tlch-LZD}
    wait until element is enabled and click element    ${linked_goods_baby_shop}
    wait until element is enabled    ${tlch_danh_sach_hang_lien_ket}
    sleep    2s
    run keywords    input text    ${textbox_timtheo_mahh_shopee_lzd}    ${seller_SKU_l1}    AND    Press Keys    ${textbox_timtheo_mahh_shopee_lzd}    ENTER
    sleep    2s
    ${result_search}    get text    ${tlch_table_role_return}
    should contain    ${result_search}    Chọn hàng liên kết
    #step 2: click Hàng Hoá -> chọn danh mục -> tìm kiếm sản phẩm test (Hoa Tai Nữ Thiên Nga) -> click vào sản phẩm
    go to    ${san_pham_page}
    wait until element is enabled and click element    ${search_mahang_tenHang}
test
    log     1
#    Login To AutoTMDT   ${URL}    ${account}    ${pass}
*** Keywords ***
Test Setup For Mapping HH Trung SKU L1
    [Documentation]
    ...    y/c: đăng nhập thành công autotmdt59910
    ...    Step 1: tại thiết lập cửa hàng LZD kiểm tra đã bật tự động mapping khi trùng SKU và mã hàng -> nếu chưa bật thì bật lại
#    Login To AutoTMDT   ${URL}    ${account}    ${pass}
    go to      ${thiet_lap_cua_hang_LZD}
    wait until element is enabled and click element    ${tlch-LZD}
    wait until element is enabled and click element    ${tlch_quan_ao_bb_shop}
    sleep    1s
    ${auto_link_if_same_sku_ON}    get element count    ${auto_link_if_same_sku_ON}
    run keyword if    '${auto_link_if_same_sku_ON}'!='1'    click element    ${auto_link_if_same_sku_ON}
    reload page

