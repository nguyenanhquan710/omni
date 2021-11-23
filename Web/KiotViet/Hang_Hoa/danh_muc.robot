*** Settings ***
Library        String.py
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
*** Keywords ***
Đi đến 'Hàng hoa danh mục'
    go to   ${url_hang_hoa_danh_muc}
    wait until page finish loading

Danh sách hàng hoá theo điều kiện trên trang danh mục
    [Arguments]    ${lien_ket_kenh_ban}=Tất cả    ${loai_hang}=Hàng hóa thường    ${nhom_hang}=Tất cả    ${ton_kho}=Tất cả
#    wait element and click      //label[@class="checked"][.="${loai_hang}"]
    scroll element into view    ${xpath_lien_ket_kenh_ban_box}
    execute javascript    window.scrollTo(0, 300);
    ${xpath_chon_lien_ket_kenh_ban}    replace string using regexp    ${xpath_chon_lien_ket_kenh_ban}    {}     ${lien_ket_kenh_ban}
    click element    ${xpath_chon_lien_ket_kenh_ban}
    sleep    1s
    wait until page finish loading
    ${table_list}    get text     ${table_danh_sach_hang_hoa}
    log    ${table_list}
    ${list_hang_hoa}    get regexp matches    ${table_list}     ---\\n(.*).\\n(.*)   1    2
    ${list_ma_hang_hoa}    get regexp matches    ${table_list}    ---\\n(.*).\\n(.*)    1
    ${list_ten_hang_hoa}   get regexp matches    ${table_list}     ---\\n(.*).\\n(.*)    2
    log    ${list_ten_hang_hoa}
    log    ${list_ma_hang_hoa}
    log      ${list_hang_hoa}
    [Return]    ${list_ten_hang_hoa}    ${list_ma_hang_hoa}

Tìm kiếm hàng hoá trên trang danh mục hàng hoá
    [Documentation]   tìm theo tên hàng hoá hoặc mã hàng hoá
    [Arguments]    ${ten_san_pham}
    wait until page finish loading
    wait element and input text    ${text_box_tim_kiem_hang_hoa}     ${ten_san_pham}
    press keys    ${text_box_tim_kiem_hang_hoa}    ENTER
    wait until element is visible    //strong[@class="ng-binding"][.="${ten_san_pham}"] | //h3[@class="title ng-binding"][text()="${ten_san_pham}"]    timeout=10s

Đổi mã hàng hoá KV
    [Documentation]    cần vào trang danh mục hàng hoá, tìm kiếm hàng hoá để đổi mã hàng.
    ...    NOTE: Keyword hay đi cùng key "Tìm kiếm hàng hoá trên trang danh mục hàng hoá "nên sử dụng mã hàng hoá để tìm kiếm
    ...    vì nó chỉ cho 1 kết quả duy nhất, nếu sử dụng tên hàng hoá sẽ dễ ra nhiều kết quả tìm kiếm
    [Arguments]    ${ten_san_pham}    ${ma_hang_hoa_new}
    page should contain element    //h3[@class="title ng-binding"][text()="${ten_san_pham}"] | //strong[@class="ng-binding"][text()="${ten_san_pham}"]
    wait element and click    ${btn_cap_nhat_hh}
    Execute JavaScript Wait Till Element Has Value    ${textbox_cap_nhat_ten_hang_hoa}    ${ten_san_pham}
    wait element and input text    ${textbox_sua_hh_ma_hang}    ${ma_hang_hoa_new}
    wait element and click    ${btn_cap_nhat_hh_luu}
    RUN KEYWORD AND IGNORE ERROR    click element  ${btn_onConfirm}
    wait until element is not visible    ${btn_cap_nhat_hh_luu}
#    wait until element is visible    //strong[@class="ng-binding"][text()="${ma_hang_hoa_new}"]    timeout=20s

Thông tin liên kết kênh bán trên trang danh mục hàng hoá
    [Documentation]    lấy thông tin trên Liên kết kênh bán tại trang Hàng hoá -> danh mục
    [Arguments]     ${ten_kenh_ban}
    ${ten_kenh_ban}    convert to title case     ${ten_kenh_ban}
    wait until page finish loading
    wait element and click    ${xpath_hh_lien_ket_kenh_ban}
    wait until page finish loading
    ${table_lien_ket_kenh_ban}    replace string using regexp    ${table_lien_ket_kenh_ban}     {}    ${ten_kenh_ban}

    ${results}    wait element and get text    ${table_lien_ket_kenh_ban}
    [Return]    ${results}

*** Variables ***
${btn_onConfirm}    (//button[.="Đồng ý"])[last()]
${toast_msg}     //div[@class="toast-message"][.="Cập nhật dữ liệu thành công"]
${btn_cap_nhat_hh_luu}    //a[@ng-enter="SaveProduct()"]
${btn_cap_nhat_hh}     //*[@id="tabstrip-1"]/div[2]/a[.=" Cập nhật"]
${textbox_sua_hh_ma_hang}    //input[@kv-valid-special-chars="Mã hàng"]
${text_box_tim_kiem_hang_hoa}     //input[@placeholder="Theo mã, tên hàng" and @ng-model="filterQuickSearch"]
${xpath_chon_lien_ket_kenh_ban}    //h3[@class="leftTitle cursor"]/following-sibling::aside//label[.="{}"]    #chọn loại hàng goá trên liên kết kênh bán
${xpath_lien_ket_kenh_ban_box}    //article[@ng-show="channelTypes.length > 0"]
${table_danh_sach_hang_hoa}    //*[@id="products"]
${url_hang_hoa_danh_muc}                ${web_url}/#/Products
${input_tim_kiem_hh}                //input[@placeholder="Tìm kiếm tên hàng"]
${label_input_gia_popup}            //label[@class="control-label ng-binding"]
${textbox_cap_nhat_ten_hang_hoa}     //input[@kv-valid-special-chars='Tên hàng']
#tab liên kết kênh bán
${xpath_hh_lien_ket_kenh_ban}     //span[@class="k-link"][text()="Liên kết kênh bán"]
${table_lien_ket_kenh_ban}      //b[@class="ng-binding" and text()="{}"]/ancestor::div[@ng-repeat="channelType in channelTypes"]
