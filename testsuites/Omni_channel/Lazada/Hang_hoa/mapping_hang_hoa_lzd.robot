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
${URL}    https://autotmdt59910.kvpos.com:59923/man/#/DashBoard
${account}    admin
${pass}    123
${thiet_lap_cua_hang_LZD}         https://autotmdt59910.kvpos.com:59923/man/#/PosParameter#tab-product
${san_pham_page}    https://autotmdt59910.kvpos.com:59923/man/#/Products     #https://testz5.kiotviet.vn/man/#/Products
${seller_SKU_l1}    123456    #GẤU BÔNG MINI
${ten_hang_map1}     gấu bông mini
${ten_hang_map2}     Hoa Tai Nữ Thiên Nga
${ten_hang_map3}    Đầm Baby Doll Cực Xinh
${seller_SKU_l3}    456789
${shop1}    QUẦN ÁO BABY
${shop2}    KiotViet
${seller_SKU_l2}    02468    #SHOP A Hoa Tai Nữ Thiên Nga, mã sku nhà bán: 02468    ->   SHOP B MẶT HÀNG: dao nhỏ: 02468, (SKU Seller: 02468)
${ma_hang_hoa_tc3}    abc13579    # == seller sku abc13579 trên sàn

#biến trên sàn seller center LZD
${Seller_LZD_add_goods}    https://sellercenter.lazada.vn/apps/product/publish?
#sản phẩm A trên Snà LZD đã liên kết với sản phẩm B trên KV
${seller_sku_of_goods_1}     016789    #tên sp trên sàn "Dao rọc giấy"
${good_name_KV}     Dao nhỏ
${goods1_name_onLZD_seller}    Dao rọc giấy
${change_code_of_goods}    LZDMAPPHH10
${seller_SKU_banh_ngot}    66778899     # tên bánh ngọt loại 1
${ma_hang_banh_ngot_KV}    banhNgotL1
${ten_hang_hoa_banh_ngot}    Bánh ngọt tc1
#TC LZDMAPPHH3

*** Test Cases ***
shop_tren_san_co_mot_sp_trung_sku_ma_hang
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Tags]      LZDMAPP    LZDMAPPHH1    LZDMAPPHH6
    [Setup]    Test Setup For Mapping HH Trung SKU L1

    #step 2: click Hàng Hoá -> chọn danh mục -> tìm kiếm sản phẩm test (Hoa Tai Nữ Thiên Nga) -> click vào sản phẩm
    go to    ${san_pham_page}
    wait until element is enabled    ${hang_hoa_table}    timeout=2m
    tim kiem hang hoa tren trang danh muc    ${ten_hang_hoa_banh_ngot}
    # sua lai seller id sao cho ma hang trùng SKU
    wait until element is enabled and input text     ${sua_hh_ma_hang}    ${seller_SKU_banh_ngot}
    click element    ${edit_hh_save}
    wait until element is enabled    //strong[@class="ng-binding"][text()="${seller_SKU_banh_ngot}"]    timeout=1m
    #step 3: check "Liên kết kênh bán" kiểm tra "Hàng trên kênh bán" , có liên kết sản phẩm
    click element    ${hh_lien_ket_kenh_ban}
    run keywords    wait until element is enabled    ${lien_ket_kenh_ban_lazada}    AND    Sleep    2s
    ${sp_lien_ket}    get text    ${lien_ket_kenh_ban_lazada}
    should match regexp    ${sp_lien_ket}    ${shop1}.*${seller_SKU_banh_ngot}.*bánh ngọt loại 1
    #step 4, truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo  hàng A (trên sàn sku 02468) tự động liên kết với hàng B
    ${results2}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_banh_ngot}
    should match regexp    ${results2}    bánh ngọt loại 1\\n.*${seller_SKU_banh_ngot}\\n.*${ten_hang_hoa_banh_ngot}
    # thêm sản phẩm mới có SKU trùng với sản phẩm A
    them hang hoa tren trang danh muc hang hoa    ${seller_SKU_banh_ngot}    ${ten_hang_map2}
    #báo Mã hàng đã tồn tại và không cho thêm hàng hoá
    element should be enabled     //div[@class="toast-message"][text()="Mã hàng: ${seller_SKU_banh_ngot} đã tồn tại"]
    [Teardown]    Test Teardown For Mapping HH Trung SKU L1

Nhieu_shop_tren_san_trung_sku_co_san_pham_trung_SKU_voi_ma_hang
    [Documentation]
    ...    DATA TEST
    ...    - Shop A có sp A1 có sku 123     -Shop B có sp B1,B2 có sku 123      -SP C ở kv có mã hàng 123
    ...    EXPECT RESULTS
    ...     -Tự động lien kết radom 1 sp trên sàn có sku trùng mã hàng ở kv
    [Tags]      LZDMAPP    LZDMAPPHH3
    [Setup]    Test Setup For Mapping HH Trung SKU L2
     #click Hàng Hoá -> chọn danh mục -> tìm kiếm sản phẩm test (Hoa Tai Nữ Thiên Nga) -> click vào sản phẩm
    reload page
    go to    ${san_pham_page}
    wait until element is enabled    ${search_mahang_tenHang}    timeout=10s
    sleep    3s
    tim kiem hang hoa tren trang danh muc    ${ten_hang_map2}
    # sua lai seller id sao cho ma hang trùng SKU
    wait until element is enabled and input text     ${sua_hh_ma_hang}    ${seller_SKU_l2}
    click element    ${edit_hh_save}
    wait until element is enabled    //strong[@class="ng-binding"][text()="${seller_SKU_l2}"]    timeout=1m
    #step 3: check "Liên kết kênh bán" kiểm tra "Hàng trên kênh bán" , có liên kết sản phẩm
    click element    ${hh_lien_ket_kenh_ban}
    run keywords    wait until element is enabled    ${lien_ket_kenh_ban_lazada}    AND    Sleep    2s
    ${sp_lien_ket}    get text    ${lien_ket_kenh_ban_lazada}
    should match regexp    ${sp_lien_ket}    KiotViet.* - 02468 - dao nhỏ\\n.*\\n.*QUẦN ÁO BABY.*- 02468 - Hoa Tai Nữ Thiên Nga
    #step 4, truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo  hàng A (trên sàn sku 02468) ở shop 1 tự động liên kết với hàng C trên KV
    ${results1}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_l2}
    should match regexp    ${results1}    Hoa Tai Nữ Thiên Nga\n.*02468\n.*Hoa Tai Nữ Thiên Nga\n02468
    reload page
    #step 4, truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo  hàng B (trên sàn sku 02468) tự động liên kết với hàng C trên KV
    ${results2}    tim kiem danh sach hang lien ket    lazada    ${shop2}    ${seller_SKU_l2}
    should match regexp    ${results2}     dao nhỏ\\n.*02468\\nHoa Tai Nữ Thiên Nga\\n02468
    [Teardown]    Test Teardown For Mapping HH Trung SKU L2

lien_ket_trung_SKU_tren_san_va_ma_hang_KV_lan_thu_N
    [Documentation]      Liên kết trùng SKU trên sàn và mã hàng kv lần thứ n
    ...    STEP    1: sp ở kv đã được liên kết tới 1 sp trên sàn không trùng sku
    ...            2: bật tự động mapping khi trùng SKU và mã hàng.
    ...    DATA TEST;
    ...    1:SP A trên sàn đã được liên kết tới sp C Ở KV ( A và  C không trùng sku)
    ...    2: Bật tự động mapping
    ...    3: Trên sàn có sp D có sku trùng mã hàng với  C ở kv
    ...     EXPECT RESULTS   1: chỉ lưu liên kết 1 -1:  sp A với C
    [Tags]    LZDMAPP    LZDMAPPHH4
#    [Setup]
    # tắt tự động liên kết nếu trùng SKU
    OFF tu dong lien ket hang hoa khi trung SKU    lazada    ${shop1}
    #đảm bảo  có hàng A  đã liên kết với hàng C trên KV (hàng A và C ko trùng SKU)
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_l3}
    should match regexp    ${result_search}    ${ten_hang_map3}\\n.*${seller_SKU_l3}\\n.*Đầm Baby doll\\n.*${ma_hang_hoa_tc3}
    # bật tự động mapping
    ON tu dong lien ket hang hoa khi trung SKU        lazada    ${shop1}
    # tìm kiếm sản phẩm D trên sàn, ko có sản phẩm liên kết nào với hàng trên KV
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${ma_hang_hoa_tc3}
    should contain    ${result_search}    Chọn hàng liên kết
    # check lại sản phẩm A vẫn liên kết với C
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_l3}
    should match regexp    ${result_search}    ${ten_hang_map3}\\n.*${seller_SKU_l3}\\n.*Đầm Baby doll\\n.*${ma_hang_hoa_tc3}

lien_ket_san_pham_thuong_khong_trung_SKU
    [Documentation]
    ...    Liên kết sp thường không trùng SKU
    ...    DATA TEST
    ...    1: Liên kết tay sp A trên sàn tới sp C Ở KV .
    ...    2: Thực hiện liên kết tay thêm sp B trên sàn tới sp C
    ...    EXPECT RESULTS
    ...    1:Lưu liên kết thành công sp A tới C
    ...    2: Không thể liên kết sp B tới C
    [Tags]    LZDMAPP    LZDMAPPHH5
#    OFF tu dong lien ket hang hoa khi trung SKU    lazada    ${shop1}
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_l1}    n
    should contain    ${result_search}    Chọn hàng liên kết
    #Liên kết tay sp A trên sàn tới sp C Ở KV
    RUN KEYWORDS    click element    ${chon_hang_lien_ket}   AND    input text    ${input_chon_hang_lk}    ${ten_hang_map1}
    press keys    ${input_chon_hang_lk}    ENTER
    sleep    5s
    ${result_search}    get text    ${tlch_table_role_return}
    #Lưu liên kết thành công sp A tới C
    should match regexp    ${result_search}    GẤU BÔNG MINI\\n.*${seller_SKU_l1}\\n.*${ten_hang_map1}\\n.*Giá: 200,000
    #Thực hiện liên kết tay thêm sp B trên sàn tới sp C
    reload page
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${ma_hang_hoa_tc3}    n
    should contain    ${result_search}    Chọn hàng liên kết
    RUN KEYWORDS    click element    ${chon_hang_lien_ket}   AND    input text    ${input_chon_hang_lk}    ${ten_hang_map1}
    press keys    ${input_chon_hang_lk}    ENTER
    sleep    2s
    ${result_search}    get text    ${tlch_table_role_return}
    [Teardown]    Teardown lien ket san pham thuong khong trung SKU

them_SP_tren_KV_Ma_hang_trung_voi_SKU_tren_san
    [Documentation]
    ...    A. 1: Tự động liên kết sp trên kv tới 1 sp trên sàn trùng sku-mã hàng
    ...    STEP
    ...   "1: Bật tự động mapping khi trùng SKU và mã hàng
    ...    2: Thêm sp trên kv trùng mã hàng với sku của sp trên sàn"
    ...    EXPECT RESULTS
    ...    1: Tự động liên kết sp trên kv tới 1 sp trên sàn trùng sku-mã hàng
    ...
    ...    B. Không tự động mapping hàng trùng sku với mã hàng
    ...    "1: tắt tự động mapping khi trùng SKU và mã hàng
    ...    2: Thêm sp trên kv trùng mã hàng với sku của sp trên sàn"
    [Tags]     LZDMAPP    LZDMAPPHH7
    [Setup]  OFF tu dong lien ket hang hoa khi trung SKU    lazada    ${shop1}
    ${san_pham_kv}    set variable    Đầm Baby doll
    #step 1: đảm bảo hàng A trên sàn chưa liên kết với loại hàng hoá nào
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${ma_hang_hoa_tc3}
    should contain    ${result_search}    Chọn hàng liên kết
    #step 2: click Hàng Hoá -> chọn danh mục -> tìm kiếm sản phẩm test -> click vào sản phẩm
    reload page
    go to    ${san_pham_page}
    wait until element is enabled    ${search_mahang_tenHang}    timeout=10s
    sleep    3s
    tim kiem hang hoa tren trang danh muc    ${san_pham_kv}
    # sua lai seller id sao cho ma hang trùng SKU
    wait until element is enabled and input text     ${sua_hh_ma_hang}    ${ma_hang_hoa_tc3}
    click element    ${edit_hh_save}
    wait until element is enabled    //strong[@class="ng-binding"][text()="${ma_hang_hoa_tc3}"]    timeout=1m
    #step 3: check "Liên kết kênh bán" kiểm tra "Hàng trên kênh bán" , có liên kết sản phẩm
    click element    ${hh_lien_ket_kenh_ban}
    run keywords    wait until element is enabled    ${lien_ket_kenh_ban_lazada}    AND    Sleep    2s
    ${sp_lien_ket}    get text    ${lien_ket_kenh_ban_lazada}
#    should match regexp    ${sp_lien_ket}    QUẦN ÁO BABY 6397581985 - 123456 - GẤU BÔNG MINI
    #step 4, truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo  hàng A (trên sàn sku 02468) tự động liên kết với hàng B
    ${results2}    tim kiem danh sach hang lien ket    lazada    QUẦN ÁO BABY    ${seller_SKU_l1}
    should match regexp    ${results2}    Chọn hàng liên kết
    #THÊM SẢN PHẨM  Thêm sp trên kv trùng mã hàng với sku của sp trên sàn
    [Teardown]   Sua lai ma hang hoa tren trang danh muc hang hoa    ${san_pham_kv}    LZDMAPPHH7


sua_ma_hang_tren_KV_khi_OFF_xoa_lien_ket_khi_ma_hang_hoa_SKU_thay_doi
    [Documentation]
    ...     Step       data     ${seller_sku_of_goods_1}     016789    tên sp trên sàn "Dao rọc giấy"    ${good_name_KV}     Dao nhỏ
    ...    "1: tắt  "" xóa liên kết khi mã hàng-sku thay đổi""
    ...    2: 1 sp trên kv đang được lk tới 1 sp trên sàn
    ...    3: Sửa mã hàng trên kv
    ...    4: Thực hiện thêm liên kết sp bạn vừa sửa mã tới một sp khác trên sàn ( check cả case liên kết tay và auto mapping)"
    ...
    ...    EXPECT RESULTS
    ...    "1: Update mã hàng mới cho sp trên kv ở ds hàng liên kết
    ...    2: Không hủy liên kết sp.
    ...    3: Không thể thêm liên kết"

    [Tags]     LZDMAPP    LZDMAPPHH10

    off xoa lien ket hang hoa neu ma hang - sku thay doi    lazada     ${shop1}
    ${res}    tim kiem danh sach hang lien ket     lazada    ${shop1}    ${seller_sku_of_goods_1}
    should match regexp    ${res}    ${goods1_name_onLZD_seller}\n.*${seller_sku_of_goods_1}\n.*${good_name_KV}\n.*${seller_sku_of_goods_1}
    # Sửa mã hàng trên kv
    Sua lai ma hang hoa tren trang danh muc hang hoa     ${good_name_KV}    ${seller_sku_of_goods_1}
    # 4: Thực hiện thêm liên kết sp bạn vừa sửa mã tới một sp khác trên sàn ( check cả case liên kết tay và auto mapping)"
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_l1}    n
    should contain    ${result_search}    Chọn hàng liên kết
    #Liên kết tay sp A trên sàn tới sp C Ở KV
    RUN KEYWORDS    click element    ${chon_hang_lien_ket}   AND    input text    ${input_chon_hang_lk}    ${good_name_KV}
    press keys    ${input_chon_hang_lk}    ENTER
    sleep    5s
    ${result_search}    get text    ${tlch_table_role_return}
    #check không thể liên kết
    should not contain    ${result_search}    ${good_name_KV}
    # check ko huỷ liên kết khi mã hàng thay đổi
    reload page
    ${res}    tim kiem danh sach hang lien ket     lazada    ${shop1}    ${seller_sku_of_goods_1}
    should match regexp    ${res}    ${goods1_name_onLZD_seller}\n.*${seller_sku_of_goods_1}\n.*${good_name_KV}\n.*${seller_sku_of_goods_1}
    [Teardown]    Sua lai ma hang hoa tren trang danh muc hang hoa     ${good_name_KV}    ${change_code_of_goods}


sua_ma_hang_tren_KV_khi_bat_xoa_lien_ket_khi_ma_hang_SKU_thay_doi
    [Documentation]    Sửa mã hàng trên kv  khi bật  " xóa liên kết khi mã hàng-sku thay đổi"
    ...    1: bật " xóa liên kết khi mã hàng-sku thay đổi"
    ...    2: 1 sp trên kv đang được lk tới 1 sp trên sàn
    ...    3: Sửa mã hàng trên kv
    ...    4: Thực hiện thêm  liên kết sp bạn vừa sửa mã tới một sp khác trên sàn ( check case liên kết tay và case auto mapping)
    ...    EXPECT RESULTS
    ...    1: Update mã hàng mới cho sp bạn vừa sửa2: Ngắt liên kết cũ
    ...    3: Lưu liên kết mới

    [Tags]    LZDMAPP    LZDMAPPHH11
    #case 1 auto mapping
    # 1 sp trên kv đang được lk tới 1 sp trên sàn
    ${res}    tim kiem danh sach hang lien ket     lazada    ${shop1}    ${seller_sku_of_goods_1}
    should match regexp    ${res}    ${goods1_name_onLZD_seller}\\n.*${seller_sku_of_goods_1}\\n.*${good_name_KV}\\n.*${seller_sku_of_goods_1}
    #on xoa liên kết
    on xoa lien ket hang hoa neu ma hang - sku thay doi    lazada     ${SHOP1}
    on tu dong lien ket hang hoa khi trung sku       lazada     ${shop2}
     # 4: kiểm tra hàng C trên sàn cần liên kết với hàng B trên KV chưa liên kết với hàng hoá nào
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_l1}    n
    should contain    ${result_search}    Chọn hàng liên kết
    # Sửa mã hàng B trên kv trùng với hàng C
    Sua lai ma hang hoa tren trang danh muc hang hoa     ${good_name_KV}    ${seller_SKU_l1}
    #tìm kiếm lại hàng A, check đã xoá liên kết với B
    sleep    20s
    ${res}    tim kiem danh sach hang lien ket     lazada    ${shop1}    ${seller_sku_of_goods_1}
    should contain    ${res}    Chọn hàng liên kết
    #tìm kiếm hàng C
    ${res}    tim kiem danh sach hang lien ket     lazada    ${shop1}    ${seller_SKU_l1}
    should match regexp    ${res}    GẤU BÔNG MINI\\n.*${seller_SKU_l1}\\n.*${good_name_KV}\\n.*${seller_SKU_l1}
    Sua lai ma hang hoa tren trang danh muc hang hoa     ${good_name_KV}    ${seller_sku_of_goods_1}
    sleep    20s
    #case 2 tắt auto mapping, liên kết tay
    OFF tu dong lien ket hang hoa khi trung SKU    lazada    ${shop1}
    ${res}    tim kiem danh sach hang lien ket     lazada    ${shop1}    ${seller_SKU_l1}    n
    should contain    ${result_search}    Chọn hàng liên kết
    #Liên kết tay sp A trên sàn tới sp C Ở KV
    RUN KEYWORDS    click element    ${chon_hang_lien_ket}   AND    input text    ${input_chon_hang_lk}    ${good_name_KV}
    press keys    ${input_chon_hang_lk}    ENTER
    sleep    5s
    ${result_search}    get text    ${tlch_table_role_return}
    [Teardown]    teardown for LZDMAPPHH11
xoa_san_pham_tren_kv_sau_khi_lien_ket
    [Documentation]    ngắt liên kết hàng hóa
    [Tags]      LZDMAPP    LZDMAPPHH11
#    [Setup]
    ${goods_for_delete}    set variable     sản phẩm này để xoá
    #đảm bảo hàng A chưa liên kết với sản phẩm B nào trên sàn
    ${result_search}    tim kiem danh sach hang lien ket      lazada    ${shop1}    ${seller_SKU_l1}
    should contain    ${result_search}    Chọn hàng liên kết
    #on tự động mapping hh nếu trùng sku
    ON tu dong lien ket hang hoa khi trung SKU        lazada    ${shop1}
    # tạo 1 hàng hoá có sku trùng để liên kết
    them hang hoa tren trang danh muc hang hoa    ${seller_SKU_l1}    ${goods_for_delete}
    # chờ thời gian trễ
    sleep    40s
    # kiểm tra đã liên kết A-B
    reload page
    ${result_search2}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_l1}
    should match regexp    ${result_search2}    GẤU BÔNG MINI\\n.*${seller_SKU_l1}\\n.*${goods_for_delete}\\n.*${seller_SKU_l1}
    # xoá mặt hàng B trên sàn
    go to    ${san_pham_page}
    WAIT UNTIL ELEMENT IS ENABLED AND CLICK ELEMENT    ${hh_dropdown-toggle}
    sleep    1s
    wait until element is enabled and input text    ${hh_input_quickSearch}     ${ten_san_pham}
    click element    //button[@ng-click="quickSearch()"]
    sleep    2s
    execute javascript      window.scroll(0,600)
    wait until element is enabled and click element     ${delete_goods_btn}
    wait until element is enabled and click element     ${confirm_delete_goods}
    sleep    2s
    # confirm đã ngắt liên kết hàng hóa
    ${result_search}    tim kiem danh sach hang lien ket      lazada    ${shop1}    ${seller_SKU_l1}
    should contain    ${result_search}    Chọn hàng liên kết
    return if


*** Keywords ***
teardown for LZDMAPPHH11
    Sua lai ma hang hoa tren trang danh muc hang hoa     ${good_name_KV}    ${seller_sku_of_goods_1}
    ON tu dong lien ket hang hoa khi trung SKU        lazada    ${shop1}
    sleep    10s
    off xoa lien ket hang hoa neu ma hang - sku thay doi    lazada     ${shop1}


Test Setup For Mapping HH Trung SKU L1
    [Documentation]
    ...    y/c: đăng nhập thành công autotmdt59910
    ...    Step 1: tại thiết lập cửa hàng LZD kiểm tra đã bật tự động mapping khi trùng SKU và mã hàng -> nếu chưa bật thì bật lại
    ...    Truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo không có hàng A nào liên kết với hàng trên KV
    ON tu dong lien ket hang hoa khi trung SKU        lazada    ${shop1}
    #Tuy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo không có hàng A nào liên kết với hàng trên KV
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_banh_ngot}
    should contain    ${result_search}    Chọn hàng liên kết
Test Teardown For Mapping HH Trung SKU L1
    [Documentation]   trả lại trạng thái trước khi test
    ...    step 1: tắt tự động liên kết nếu trùng SKU
    ...    step 2: tại Danh mục hàng "xx " trên KV đổi lại tên thư mục sản phẩm ->
    ...    step 3: xoá liên kết sản phẩm với sàn
    ...    close all browser

    reload page
    OFF tu dong lien ket hang hoa khi trung SKU    lazada    ${shop1}
#    sua lai seller id sao cho ma hang KHÔNG trùng SKU
    Sua lai ma hang hoa tren trang danh muc hang hoa     ${ten_hang_hoa_banh_ngot}    banhngotl1
    #xoá liên kết sản phẩm với sàn
    tim kiem danh sach hang lien ket    lazada    QUẦN ÁO BABY    ${seller_SKU_banh_ngot}    xs
    wait until element is enabled and click element    ${delete_hang_lien_ket_btn}
    sleep    3s
Test Setup For Mapping HH Trung SKU L2
    [Documentation]
    ...    y/c: đăng nhập thành công autotmdt59910
    ...    Step 1: tại thiết lập cửa hàng LZD kiểm tra đã bật tự động mapping khi trùng SKU và mã hàng -> nếu chưa bật thì bật lại
    ...     Truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo không có hàng A trên shop A nào liên kết với hàng trên KV
    ON tu dong lien ket hang hoa khi trung SKU        lazada    ${shop1}
    on tu dong lien ket hang hoa khi trung sku     lazada   ${shop2}
    #Truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo không có hàng A trên shop A nào liên kết với hàng trên KV
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop1}    ${seller_SKU_l2}
    should contain    ${result_search}    Chọn hàng liên kết
    # #Truy cập thiết lập cửa hàng -> LZD -> CLICK Danh sách hàng liên kết -> đảm bảo không có hàng B nào trên shop B liên kết với hàng trên KV
    ${result_search}    tim kiem danh sach hang lien ket    lazada    ${shop2}    ${seller_SKU_l2}
    should contain    ${result_search}    Chọn hàng liên kết

Test Teardown For Mapping HH Trung SKU L2
    [Documentation]    - tại Danh mục hàng " Hoa Tai Nữ Thiên Nga " trên KV đổi lại tên thư mục sản phẩm ->
    ...    - kiểm tra check "Liên kết kênh bán" kiểm tra "Hàng trên kênh bán" xoá liên kết sản phẩm nào với SHOP A +B
    reload page
    OFF tu dong lien ket hang hoa khi trung SKU    lazada    ${shop1}
    OFF tu dong lien ket hang hoa khi trung SKU    lazada     ${shop2}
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
    OFF tu dong lien ket hang hoa khi trung SKU    lazada    ${shop1}
    #xoá liên kết sản phẩm với sàn
    tim kiem danh sach hang lien ket    lazada    QUẦN ÁO BABY    ${seller_SKU_l1}
    wait until element is enabled and click element    ${delete_hang_lien_ket_btn}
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