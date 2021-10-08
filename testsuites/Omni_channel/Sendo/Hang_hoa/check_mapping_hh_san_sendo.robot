*** Settings ***
#Suite Setup       Init Test Environment    ${env}    ${remote}    ${account}    ${headless_browser}
Suite Setup        Login To AutoTMDT   ${URL}    ${account}    ${pass}
Suite Teardown     After Test
Library           Selenium2Library
Library           pabot.PabotLib
Resource          ../../../../core/Thiet_lap/thiet_lap_cuahang_list_action.robot
Resource          ../../../../core/Thiet_lap/thiet_lap_cuahang_list_page.robot
Resource          ../../../../core/API/api_thietlap.robot
Resource          ../../../../core/common_key.robot
Resource          ../../../../prepare/Hang_hoa/Sources/hanghoa.robot
Resource          ../../../../core/hang_hoa/hang_hoa_add_action.robot
Resource          ../../../../core/hang_hoa/hanghoa_list_search.robot
*** Variables ***
${URL}    https://autotmdt59910.kvpos.com:59923/man/
${account}    admin
${pass}    123
${KV_page_danh_muc_hang_hoa}    https://autotmdt59910.kvpos.com:59923/man/#/Products
${KV_thiet_lap_cua_hang_page}    https://autotmdt59910.kvpos.com:59923/man/#/PosParameter#tab-product
${sendo_quan_li_site}    https://ban.sendo.vn/
${sendo_danh_sach_san_pham}    https://ban.sendo.vn/san-pham
${sendo_shop}    KiotvietTest
${sendo_shop2}    Kiotviet2021
# sản phẩm test
#SENDOMAPPHH1
${ten_spTest_san_sendo_1}    Sản phẩm test
${SKU_spTest1}    123456789
${spKV_banh_ngot_ten}    Bánh ngọt tc1    # khi sử dụng cần lưu ý trả lại mã sản phẩm sau test, sản phẩm này ko liên kết với mặt hàng nào trên bất kỳ sàn nào
${spKV_banh_ngot_mahang}   banhngotl1
${mat_hang_da_ton_tai}    san pham test 2
#SENDOMAPPHH3    Trên sàn có sp D có sku trùng mã hàng với  C ở kv, ( A và  C không trùng sku nhưng liên kết với nhau)
${SKU_spA1_tren_sendo}    SP1234567    #tên Búp bê Elssa
${name_spA1_tren_sendo}    Búp bê Elssa
${code_spC1_tren_KV}    SKU42121     #tên lodate
${name_spC1_tren_KV}    lodate
${SKU_spD1_tren_sendo}    SKU42121    # tên Gấu bông xinh xắn
# SENDOMAPPHH3
${sku_trung_nhieu_sp}    SKU00002    #Chuột nhồi bông nhiều màu - Xanh nước biển- SKU00002, Hộp bút thỏ bông - Cam- SKU00002, Khủng long màu - 14- SKU00002
${name_spC2_tren_KV}    tranh vẽ 012    #   mã hàng SENDOMAPPHH2
#${}

*** Test Cases ***

Lien_ket_trung_SKU_tren_san_va_ma_hang_KV_lan_dau_loai_1
    [Documentation]    1 shop trên sàn có 1 sp trùng sku và mã hàng
    ...    STEP "1: Bật tự động mapping  khi trùng SKU và mã hàng"
    ...    DATA TEST
    ...    "-1 shop trên sàn có 1 Sp A trên sàn có SKU và 123
    ...    -SP B trên kv có mã hàng là 123"
    ...    EXPECT RESULTS    -Tự động liên kết hàng A và hàng B
    [Tags]    SENDOMAP   SENDOMAPPHH1
   ON tu dong lien ket hang hoa khi trung SKU       sendo    ${sendo_shop}
    #Tuy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo không có hàng A nào liên kết với hàng trên KV
    ${result_search}    tim kiem danh sach hang lien ket    sendo    ${sendo_shop}    ${SKU_spTest1}
    should contain    ${result_search}    Chọn hàng liên kết
    Sua lai ma hang hoa tren trang danh muc hang hoa     ${spKV_banh_ngot_ten}    ${SKU_spTest1}
    #step 3: check "Liên kết kênh bán" kiểm tra "Hàng trên kênh bán" , có liên kết sản phẩm
    click element    ${hh_lien_ket_kenh_ban}
    run keywords    wait until element is enabled    ${lien_ket_kenh_ban_sendo}    AND    Sleep    2s
    ${sp_lien_ket}    get text    ${lien_ket_kenh_ban_sendo}
    should match regexp    ${sp_lien_ket}    ${sendo_shop}.*${SKU_spTest1}.*${ten_spTest_san_sendo_1}
    #step 4, truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo  hàng A (trên sàn sku 02468) tự động liên kết với hàng B
    ${results2}    tim kiem danh sach hang lien ket    sendo    ${sendo_shop}    ${SKU_spTest1}
    should match regexp    ${results2}    ${ten_spTest_san_sendo_1}\\n.*${SKU_spTest1}\\n.*${spKV_banh_ngot_ten}
    # thêm sản phẩm mới có SKU trùng với sản phẩm A
    them hang hoa tren trang danh muc hang hoa    ${SKU_spTest1}    ${mat_hang_da_ton_tai}
    #báo Mã hàng đã tồn tại và không cho thêm hàng hoá
    element should be enabled     //div[@class="toast-message"][text()="Mã hàng: ${SKU_spTest1} đã tồn tại"]
    [Teardown]    Test Teardown For Mapping HH Trung SKU L1

Shop_tren_san_co_nhieu_san_pham_trung_SKU_voi_ma_hang
    [Documentation]    1 shop trên sàn có nhiều sp trùng sku với mã hàng
    ...    STEP: 1: Bật tự động mapping  khi trùng SKU và mã hàng
    ...    DATA TEST  -1 shop trên sàn  Sp A và sp B  có SKU và 123
    ...               -SP C trên kv có mã hàng là 123
    ...    EXPECT RESULT    -Tự động lien kết radom 1 sp trên sàn có sku trùng mã hàng ở kv
    [Tags]     SENDOMAP    SENDOMAPPHH2

   ON tu dong lien ket hang hoa khi trung SKU       sendo    ${sendo_shop}
    #có nhiều sản phẩm trùng SKU trên sàn và chưa có sản phẩm nào liên kết với hàng trên KV
    ${result_search}    tim kiem danh sach hang lien ket    sendo    ${sendo_shop}    ${sku_trung_nhieu_sp}
    ${count}    get regexp matches    ${result_search}     Chọn hàng liên kết
    ${count}    get length    ${count}
    should be true    ${count}>1
    should NOT contain    ${result_search}    ${name_spC2_tren_KV}
    #sửa để sản phẩm trên kv có mã hàng trùng với SKU
    Sua lai ma hang hoa tren trang danh muc hang hoa     ${name_spC2_tren_KV}    ${sku_trung_nhieu_sp}
    #check liên kết kênh bán hàng đã liên kết với sản phẩm trên sàn
    click element    ${hh_lien_ket_kenh_ban}
    run keywords    wait until element is enabled    ${lien_ket_kenh_ban_sendo}    AND    Sleep    2s
    ${sp_lien_ket}    get text    ${lien_ket_kenh_ban_sendo}
    should match regexp    ${sp_lien_ket}    ${sendo_shop}.*${sku_trung_nhieu_sp}
    #check Tự động lien kết radom 1 sp trên sàn có sku trùng mã hàng ở kv
    ${results2}    tim kiem danh sach hang lien ket    sendo    ${sendo_shop}    ${sku_trung_nhieu_sp}
    should contain    ${results2}    ${name_spC2_tren_KV}
    [Teardown]    teardown for SENDOMAPPHH2

nhieu_shop_tren_san_co_san_pham_trung_sku_voi_ma_hang
    [Documentation]    Nhiều shop trên sàn có sp trùng sku với mã hàng
    ...    STEP: 1: Bật tự động mapping  khi trùng SKU và mã hàng
    ...    DATA TEST
    ...    - Shop A có sp A1 có sku 123
    ...    -Shop B có sp B1,B2 có sku 123
    ...    -SP C ở kv có mã hàng 123
    ...    EXPECT RESULT   1: SHOP A: tự động liên kêt sp A1 tới sp C      2: SHOP B: tự động liên kết radom 1 sp tới sp C
    [Tags]     SENDOMAP    SENDOMAPPHH3
#    [Setup]
   ON tu dong lien ket hang hoa khi trung SKU       sendo    ${sendo_shop}
   ON tu dong lien ket hang hoa khi trung SKU       sendo    ${sendo_shop}



lien_ket_trung_SKU_tren_san_va_ma_hang_kv_lan_thu_n
    [Documentation]      Liên kết trùng SKU trên sàn và mã hàng kv lần thứ n
    ...    STEP    1: sp ở kv đã được liên kết tới 1 sp trên sàn không trùng sku
    ...            2: bật tự động mapping khi trùng SKU và mã hàng.
    ...    DATA TEST;
    ...    1:SP A trên sàn đã được liên kết tới sp C Ở KV ( A và  C không trùng sku)
    ...    2: Bật tự động mapping
    ...    3: Trên sàn có sp D có sku trùng mã hàng với  C ở kv
    ...     EXPECT RESULTS   1: chỉ lưu liên kết 1 -1:  sp A với C
    ...
    [Tags]    SENDOMAP   SENDOMAPPHH4
    [Setup]    set up for SENDOMAPPHH4
    # bật tự động mapping
    ON tu dong lien ket hang hoa khi trung SKU    sendo    ${Sendo_kiotviettest_shop}
    # tìm kiếm sản phẩm D trên sàn, ko có sản phẩm liên kết nào với hàng trên KV
    ${result_search}    tim kiem danh sach hang lien ket    sendo    ${sendo_shop}    ${SKU_spD1_tren_sendo}
    should contain    ${result_search}    Chọn hàng liên kết
    # check lại sản phẩm A vẫn liên kết với C
    ${result_search}    tim kiem danh sach hang lien ket    sendo    ${sendo_shop}    ${SKU_spA1_tren_sendo}
    should match regexp    ${result_search}    ${name_spA1_tren_sendo}\\n.*${SKU_spA1_tren_sendo}\\n.*${name_spC1_tren_KV}\\n.*${code_spC1_tren_KV}


test
    on tu dong lien ket hang hoa khi trung sku    sendo    Kiotviet2021




*** Keywords ***

teardown for SENDOMAPPHH2
    OFF tu dong lien ket hang hoa khi trung SKU       sendo    ${sendo_shop}
    Sua lai ma hang hoa tren trang danh muc hang hoa     ${name_spC2_tren_KV}    SENDOMAPPHH2
    ${result_search}    tim kiem danh sach hang lien ket    sendo    ${sendo_shop}    ${sku_trung_nhieu_sp}   c
    wait until element is enabled and click element    //*[@id="grdChannelProduct"]/div[2]//tr[3]//div[2]/a
    sleep    3s

Test Teardown For Mapping HH Trung SKU L1
    [Documentation]   trả lại trạng thái trước khi test
    ...    step 1: tắt tự động liên kết nếu trùng SKU
    ...    step 2: tại Danh mục hàng "xx " trên KV đổi lại tên thư mục sản phẩm ->
    ...    step 3: xoá liên kết sản phẩm với sàn
    ...    close all browser
    reload page
    OFF tu dong lien ket hang hoa khi trung SKU       sendo    ${sendo_shop}
#    sua lai seller id sao cho ma hang KHÔNG trùng SKU
    Sua lai ma hang hoa tren trang danh muc hang hoa     ${spKV_banh_ngot_ten}    banhngotl1
    #xoá liên kết sản phẩm với sàn
    tim kiem danh sach hang lien ket    sendo    ${sendo_shop}    ${SKU_spTest1}    xs
    wait until element is enabled and click element    ${delete_hang_lien_ket_btn}
    sleep    3s

set up for SENDOMAPPHH4
    [Documentation]
    ...    step 1: truy cập trang https://autotmdt59910.kvpos.com:59923/man/ (đăng nhập admin / 123) -> bán hàng
    ...    Step 2: kiểm tra đã bật tự động mapping khi trùng SKU và mã hàng -> tắt
    ...    step 1: truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kế, tìm mã hàng A đảm bảo  có hàng A  đã liên kết với hàng C trên KV (hàng A và C ko trùng SKU)
    ...    => nếu chưa liên kết thì liên kết lại bằng tay
    OFF tu dong lien ket hang hoa khi trung SKU       sendo    ${sendo_shop}
    #đảm bảo  có hàng A  đã liên kết với hàng C trên KV (hàng A và C ko trùng SKU)
    ${result_search}    tim kiem danh sach hang lien ket    sendo    ${sendo_shop}    ${SKU_spA1_tren_sendo}
    ${check}    run keyword and return status     should match regexp    ${result_search}    ${name_spA1_tren_sendo}\\n.*${SKU_spA1_tren_sendo}\\n.*${name_spC1_tren_KV}\\n.*${code_spC1_tren_KV}
    run keyword if     '${check}'=='False'    ${result_search}    tim kiem danh sach hang lien ket    sendo    ${sendo_shop}    ${SKU_spA1_tren_sendo}    y
    run keyword if     '${check}'=='False'    RUN KEYWORDS    click element    ${chon_hang_lien_ket}   AND    input text    ${input_chon_hang_lk}    ${name_spC1_tren_KV}
    run keyword if     '${check}'=='False'    press keys    ${input_chon_hang_lk}    ENTER
    sleep    3s

them hang hoa tren trang danh muc hang hoa
    [Arguments]      ${ma_hang}     ${ten_hang}
    go to    ${san_pham_page}
    wait until element is enabled and click element    ${them_moi_hh_button}
    sleep    1s
    click element    ${them_moi_hh_link}
    wait until element is enabled and input text    ${input_ma_hang_hoa_xpath}     ${ma_hang}
    wait until element is enabled and input text    ${input_ten_hang_hoa_xpath}    ${ten_hang}
    click element    //*[@id="pro_tabs"]//kv-tab-pane[1]//kv-category-dropdownlist
    sleep    2s
    click element    //div[@class="k-list-container k-popup k-group k-reset k-state-border-up"]/div[@class="k-list-scroller"]/ul/li[3]
    click element    ${save_them_hang_hoa}
    sleep    2s