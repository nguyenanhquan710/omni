*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
*** Keywords ***
Đi đến 'Hàng hoa danh mục'
    go to   ${url_hang_hoa_danh_muc}
    wait until page finish loading

Danh sách hàng hoá theo điều kiện trên trang danh mục
    [Arguments]    ${lien_ket_kenh_ban}=Tất cả    ${loai_hang}=Tất cả    ${nhom_hang}=Tất cả    ${ton_kho}=Tất cả
    scroll element into view    ${menu_lien_ket_kenh_ban_box}
    execute javascript    window.scrollTo(0, 300);
    ${radio_chon_lien_ket_kenh_ban}    replace string using regexp    ${radio_chon_lien_ket_kenh_ban}    {}     ${lien_ket_kenh_ban}
    click element    ${radio_chon_lien_ket_kenh_ban}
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
    wait element and input text    ${textbox_tim_kiem_hang_hoa}     ${ten_san_pham}
    press keys    ${textbox_tim_kiem_hang_hoa}    ENTER
    wait until element is visible    //strong[@class='ng-binding'][.='${ten_san_pham}'] | //h3[@class='title ng-binding'][text()='${ten_san_pham}']    timeout=10s

Đổi mã hàng hoá KV
    [Documentation]    cần vào trang danh mục hàng hoá, tìm kiếm hàng hoá để đổi mã hàng.
    ...    NOTE: Keyword hay đi cùng key "Tìm kiếm hàng hoá trên trang danh mục hàng hoá "nên sử dụng mã hàng hoá để tìm kiếm
    ...    vì nó chỉ cho 1 kết quả duy nhất, nếu sử dụng tên hàng hoá sẽ dễ ra nhiều kết quả tìm kiếm
    [Arguments]    ${ten_san_pham}    ${ma_hang_hoa_new}
    page should contain element    //h3[@class="title ng-binding"][text()="${ten_san_pham}"] | //strong[@class="ng-binding"][text()="${ten_san_pham}"]
    wait element and click    ${button_cap_nhat_hh}
    Execute JavaScript Wait Till Element Has Value    ${textbox_cap_nhat_ten_hang_hoa}
    wait element and input text    ${textbox_sua_hh_ma_hang}    ${ma_hang_hoa_new}
    wait element and click    ${button_cap_nhat_hh_luu}
    RUN KEYWORD AND IGNORE ERROR    click element  ${button_onConfirm}
    wait until element is not visible    ${button_cap_nhat_hh_luu}

Thông tin liên kết kênh bán trên trang danh mục hàng hoá
    [Documentation]    lấy thông tin trên Liên kết kênh bán tại trang Hàng hoá -> danh mục
    [Arguments]     ${ten_kenh_ban}
    ${ten_kenh_ban}    convert to title case     ${ten_kenh_ban}
    wait until page finish loading
    wait element and click    ${tab_hh_lien_ket_kenh_ban}
    wait until page finish loading
    ${table_lien_ket_kenh_ban}    replace string using regexp    ${table_lien_ket_kenh_ban}     {}    ${ten_kenh_ban}

    ${results}    wait element and get text    ${table_lien_ket_kenh_ban}
    [Return]    ${results}

Chọn cập nhật hàng hóa
    wait element and click      ${button_cap_nhat_hh}
    execute javascript wait till element has value    ${textbox_cap_nhat_ten_hang_hoa}

Nhập giá trị tồn kho
    [Arguments]    ${so_luong_ton_kho}
    wait element and input text    ${input_ton_kho}    ${so_luong_ton_kho}

Nhập giá bán
    [Arguments]    ${gia_ban}
    wait element and input text    ${input_gia_ban}    ${gia_ban}

Lấy giá trị tồn kho
    ${so_luong_ton_kho}     execute javascript wait till element has value    ${input_ton_kho}
    [Return]    ${so_luong_ton_kho}

Lấy giá bán
    ${gia_ban}     execute javascript wait till element has value    ${input_gia_ban}
    [Return]    ${gia_ban}

Lưu thay đổi hàng hóa
    wait element and click    ${button_cap_nhat_hh_luu}
    wait until page finish loading

Lấy giá trị hàng hóa KH đặt
    [Arguments]    ${ten_hang_hoa}
    ${so_luong}     Execute JavaScript Get Text    //td[preceding::td[text()='${ten_hang_hoa}'] and contains(@class,'onOrderReserved')]/a
    [Return]    ${so_luong}

*** Variables ***
${button_onConfirm}                     (//button[.='Đồng ý'])[last()]
${label_msg}                            //div[@class='toast-message'][.='Cập nhật dữ liệu thành công']
${button_cap_nhat_hh_luu}               //a[@ng-enter='SaveProduct()']
${button_cap_nhat_hh}                   //*[@id='tabstrip-1']/div[2]/a[.=' Cập nhật']
${textbox_sua_hh_ma_hang}               //input[@kv-valid-special-chars='Mã hàng']
${textbox_tim_kiem_hang_hoa}            //input[@placeholder='Theo mã, tên hàng' and @ng-model='filterQuickSearch']
${radio_chon_lien_ket_kenh_ban}         //h3[@class='leftTitle cursor']/following-sibling::aside//label[.='{}']    #chọn loại hàng goá trên liên kết kênh bán
${menu_lien_ket_kenh_ban_box}           //article[@ng-show='channelTypes.length > 0']
${table_danh_sach_hang_hoa}             //*[@id='products']
${url_hang_hoa_danh_muc}                ${web_url}/#/Products
${input_tim_kiem_hh}                    //input[@placeholder='Tìm kiếm tên hàng']
${label_input_gia_popup}                //label[@class='control-label ng-binding']
${textbox_cap_nhat_ten_hang_hoa}        //input[@kv-valid-special-chars='Tên hàng']
${input_ton_kho}                        //input[@ng-model='product.OnHand']
${input_gia_ban}                        //input[@ng-model='product.BasePrice']
#tab liên kết kênh bán
${tab_hh_lien_ket_kenh_ban}             //span[@class='k-link'][text()='Liên kết kênh bán']
${table_lien_ket_kenh_ban}              //b[@class='ng-binding' and text()='{}']/ancestor::div[@ng-repeat='channelType in channelTypes']
