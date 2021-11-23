*** Settings ***
Library        String.py
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
*** Keywords ***
Đi đến trang 'Bán hàng'
    go to   ${url_ban_hang}

Click element trên trang bán hàng
    [Arguments]    ${xpath}
    wait until element is visible    ${xpath}
    ${ele}    Get WebElement   ${xpath}
    Execute Javascript    arguments[0].click();     ARGUMENTS    ${ele}

Xử lý tạo đơn với giao diện mới
    [Documentation]    chọn trải nghiệm giao diện mới, bỏ qua: đánh giá trải nhiệm, bỏ qua hướng dẫn ...
    wait until element is visible     ${btn_trai_nghiem_giao_dien_moi}    timeout=10s
    Click element trên trang bán hàng    ${btn_trai_nghiem_giao_dien_moi}
    Click element trên trang bán hàng    ${btn_bo_qua}
    run keyword and ignore error    Click element trên trang bán hàng   ${xpath_danh_gia_cua_ban}
     #chọn bán hàng nhanh
    Click element trên trang bán hàng   ${btn_chon_ban_nhanh_xpath}
    # tắt in hoá đơn
    Click element trên trang bán hàng     ${btn_may_in}
    run keyword and ignore error    Click element trên trang bán hàng    ${xpath_tat_may_in}

Tạo hoá đơn trên trang bán hàng
    [Documentation]
    [Arguments]   ${ten_san_pham_tren_KV}    ${so_luong_mua}
    Xử lý tạo đơn với giao diện mới
    Wait Element And Input Text    ${textbox_tim_mat_hang}    ${ten_san_pham_tren_KV}
    press keys     ${textbox_tim_mat_hang}    ENTER
    wait until element is visible    ${xpath_results}
    #tạo số lượng đơn đặt hàng
    wait element and input text    ${sl_dat_hang_xpath}    ${so_luong_mua}
    click element trên trang bán hàng    ${btn_thanh_toan}
    wait until element is not visible    ${btn_thanh_toan}

Tạo đơn đặt hàng trên trang bán hàng
    [Documentation]    sinhht
    ...    cần điền tham số đầu vào là tên sản phẩm, và số lượng đặt hàng
    [Arguments]     ${ten_san_pham_tren_KV}    ${so_luong_dat_hang}
    #tìm kiếm mặt hàng cần đặt và tạo hoá đơn đặt hàng
    Xử lý tạo đơn với giao diện mới
    Wait Element And Input Text    ${textbox_tim_mat_hang}    ${ten_san_pham_tren_KV}
    press keys     ${textbox_tim_mat_hang}    ENTER
    wait until element is visible    ${xpath_results}
    #tạo số lượng đơn đặt hàng
    wait element and input text    ${sl_dat_hang_xpath}    ${so_luong_dat_hang}
#    click element    ĐẶT HÀNG
    Click element trên trang bán hàng   ${xpath_dat_hang_mode}
    Click element trên trang bán hàng    ${xpath_dat_hang_stt}
    Click element trên trang bán hàng    ${btn_dat_hang}
    wait until element is not visible    ${btn_dat_hang}

Lấy mã phiếu đặt hàng trên popup xử lý đặt hàng
    Click element trên trang bán hàng   ${xpath_open_list_bar}
    Click element trên trang bán hàng    ${xpath_xu_ly_dat_hang}
    wait until element is visible    ${popup_xu_ly_dat_hang}
    ${results}    wait element and get text    ${table_xu_ly_dat_hang}
    ${ma_dat_hang}    get regexp matches    ${results}    DH\\d+
    LOG    ${ma_dat_hang}
    [Return]    ${ma_dat_hang}


*** Variables ***
${url_ban_hang}                ${URL}/newsale/#/
#trang bán hàng, giao diện mới
${btn_trai_nghiem_giao_dien_moi}    //a[.="Trải nghiệm ngay"]
${btn_bo_qua}    //a[@class="introjs-skipbutton"]
${btn_chon_ban_nhanh_xpath}    //span[@class="tabs-name"]/span[.="Bán nhanh"]
${textbox_tim_mat_hang}    //input[@placeholder="Tìm hàng hóa"]
${sl_dat_hang_xpath}    //input[@ng-model="item.Quantity"]
${xpath_dat_hang_stt}    //button[@id="saveOrder"]
${xpath_dat_hang_mode}    //button[@uib-tooltip="Chuyển sang đặt hàng"]
${xpath_results}    //div[@class="carts active"]
${xpath_danh_gia_cua_ban}    //span[.="Đánh giá của bạn"]/following::div/a
${btn_dat_hang}    //button[@class="btn btn-danger"]
#menu bar trên trang bán hàng
${xpath_open_list_bar}    //a[@class="icon-link list-bar"]
${xpath_xu_ly_dat_hang}    //span[text()="Xử lý đặt hàng"]
${popup_xu_ly_dat_hang}    //div[@kendo-window="myKendoWindow"]
${table_xu_ly_dat_hang}    //tbody[@role="rowgroup"]
#máy in
${btn_may_in}    //*[@id="printConfig"]
${xpath_tat_may_in}    (//label[@title="Tắt chế độ tự động in"])[1]
#hoá đơn
${btn_thanh_toan}    //button[@ng-click="vm.debouncedSaveTransaction()"][.="Thanh toán"]