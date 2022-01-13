*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Đi đến 'Danh mục'
    go to   ${url_hang_hoa_danh_muc}
    wait until page finish loading

Danh sách hàng hoá theo điều kiện trên trang danh mục
    [Arguments]    ${lien_ket_kenh_ban}=Tất cả    ${loai_hang}=Tất cả    ${nhom_hang}=Tất cả    ${ton_kho}=Tất cả
    scroll element into view    ${menu_lien_ket_kenh_ban_box}
    execute javascript    window.scrollTo(0, 300);
    ${radio_chon_lien_ket_kenh_ban}    replace string using regexp    ${radio_chon_lien_ket_kenh_ban}    {}     ${lien_ket_kenh_ban}
    click element    ${radio_chon_lien_ket_kenh_ban}
    wait until page finish loading
    sleep    1s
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
    [Documentation]   tìm theo tên hàng hoá hoặc mã hàng hoá, NOTE: nên tìm bằng mã sản phẩm để cho 1 kết quả duy nhất
    [Arguments]    ${ten_san_pham}
    wait until page finish loading
    wait element and input text    ${textbox_tim_kiem_hang_hoa}     ${ten_san_pham}
    press keys    ${textbox_tim_kiem_hang_hoa}    ENTER
    wait until page finish loading
    ${check}    run keyword and return status    wait until element is visible    //strong[@class='ng-binding'][.='${ten_san_pham}'] | //h3[@class='title ng-binding'][text()='${ten_san_pham}']    timeout=10s
    run keyword if    '${check}'=='False'    wait element and click     //td/span[normalize-space(text())='${ten_san_pham}'] | //td[normalize-space(text())='${ten_san_pham}']

Đổi mã hàng hoá KV
    [Documentation]    cần vào trang danh mục hàng hoá, tìm kiếm hàng hoá để đổi mã hàng
    ...    Note: biến đầu vào có thể là tên sản phẩm hoặc mã sản phẩm
    [Arguments]    ${ten_san_pham}    ${ma_hang_hoa_new}
    page should contain element    //strong[@class='ng-binding'][.='${ten_san_pham}'] | //h3[@class='title ng-binding'][text()='${ten_san_pham}']
    chọn cập nhật hàng hóa
    Execute JavaScript Wait Till Element Has Value    ${textbox_cap_nhat_ten_hang_hoa}
    wait element and input text    ${textbox_sua_hh_ma_hang}    ${ma_hang_hoa_new}
    wait element and click    ${button_cap_nhat_hh_luu}
    ${check_ma_hang_co_kt_dac_biet}    get element count    ${button_onConfirm}
    run keyword and ignore error     run keyword if    '${check_ma_hang_co_kt_dac_biet}'!='0'   click element    ${button_onConfirm}
    wait until element is not visible    ${button_cap_nhat_hh_luu}

Click liên kết kênh bán
    wait until page finish loading
    wait element and click    ${tab_hh_lien_ket_kenh_ban}

Click thông tin hàng hoá
    wait element and click    ${lable_tab_thong_tin_hh}

Mở popup liên kết hàng KV lên Tiki, Lazada, Shopee, Sendo
    [Arguments]     ${ten_kenh_ban}
    ${ten_kenh_ban}    convert to lower case     ${ten_kenh_ban}
    ${link_hang_tren_kenh_ban_new}    set variable if    "${ten_kenh_ban}"=="tiki"      (${link_hang_tren_kenh_ban})[1]
                                                  ...    "${ten_kenh_ban}"=="lazada"    (${link_hang_tren_kenh_ban})[2]
                                                  ...    "${ten_kenh_ban}"=="shopee"    (${link_hang_tren_kenh_ban})[3]
                                                  ...    "${ten_kenh_ban}"=="sendo"     (${link_hang_tren_kenh_ban})[4]
    wait element and click    ${link_hang_tren_kenh_ban_new}
    wait until element is visible     productMappingGrid

Lọc tên shop trên popup kết hàng KV lên Tiki, Lazada, Shopee, Sendo
    [Arguments]    ${ten_shop}
    [Documentation]     NOTE: CHỈ dùng được với case chọn duy nhất 1 shop trên popup liên kết hàng trên Tiki, Lazada, Shopee, Sendo
    ${checkbox_kenh_ban_lien_ket_r}    replace string using regexp    ${checkbox_kenh_ban_lien_ket}    {}    ${ten_shop}
    wait element and click    ${checkbox_kenh_ban_lien_ket_r}
    wait until element is visible     //span[@class="icon-name item-between"][.=" ${ten_shop}"]

Liên kết hàng KV lên sàn Tiki, Lazada, Shopee, Sendo
    [Documentation]    có thể nhập tên hoặc mã sku, nên nhập tên vì sàm shopee có hh có nhiều SKU
    [Arguments]     ${ten_hh_kv}    ${ten_hh_tren_san}
    ${textbox_chon_hh_tren_san_new}         replace string using regexp    ${textbox_chon_hh_tren_san}    {}    ${ten_hh_kv}
    ${textbox_input_hh_tren_sa_new}         replace string using regexp    ${textbox_input_hh_tren_san}    {}    ${ten_hh_kv}
    wait element and click              ${textbox_chon_hh_tren_san_new}
    wait element and input text         ${textbox_input_hh_tren_sa_new}     ${ten_hh_tren_san}
    wait until element is visible       ${label_goi_y_hh}
    press keys                          ${textbox_input_hh_tren_sa_new}     ENTER
    wait until page finish loading

Lấy danh sách hh ở popup liên kết hàng KV lên Tiki, Lazada, Shopee, Sendo
    ${text}    wait element and get text    ${table_lien_ket_hh_kv_san}
    log     ${text}
    [Return]    ${text}

Đóng popup liên kết hàng KV lên Tiki, Lazada, Shopee, Sendo
    wait element and click    ${button_close_popup_hh_kv_san}

Click button xoá hàng hoá trên danh mục
    Wait Element And Click    ${button_xoa_hh}
    wait element and click    ${button_confirm_delete_hh}
    #//div[@class="toast-message"][.='Xóa hàng hóa: PIB10007 thành công']

Thông tin liên kết kênh bán trên trang danh mục hàng hoá
    [Documentation]    lấy thông tin trên Liên kết kênh bán tại trang Hàng hoá -> danh mục
    [Arguments]     ${ten_kenh_ban}
    ${ten_kenh_ban}    convert to title case     ${ten_kenh_ban}
    Click liên kết kênh bán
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

Click vào Lô - hạn sử dụng
    wait element and click    ${label_lo_han_su_dung}

Lấy thông tin thẻ kho của lô hàng đầu tiên trong danh sách
    wait element and click    ${button_lo_date_dau_tien}
    ${thong_tin_chung_tu}    wait element and get text    ${table_the_kho_hang_lo_date}
    log    ${thong_tin_chung_tu}
    [Return]    ${thong_tin_chung_tu}

Đóng thông tin thẻ kho
    wait element and click    ${button_close_the_kho}
    wait until element is not visible    ${button_close_the_kho}

Lấy số lượng hàng khách hàng đã đặt
    [Documentation]   dùng sau keyword tìm kiếm hàng hoá, chỉ pass khi số lượng hàng tìm được là 1
    ${so_luong_KH_dat}    wait element and get text    ${table_KH_dat}
    [Return]    ${so_luong_KH_dat}
    
*** Variables ***
${button_onConfirm}                     (//button[.='Đồng ý'])[last()]
${label_msg}                            //div[@class='toast-message'][.='Cập nhật dữ liệu thành công']
${button_cap_nhat_hh_luu}               //a[@ng-enter='SaveProduct()']
${button_cap_nhat_hh}                   //*[@id='tabstrip-1']/div[2]/a[.=' Cập nhật']
${textbox_sua_hh_ma_hang}               //input[@kv-valid-special-chars='Mã hàng']
${textbox_tim_kiem_hang_hoa}            //input[@placeholder='Theo mã, tên hàng' and @ng-model='filterQuickSearch'] | //input[@placeholder='Tìm kiếm theo item ID, mã hàng, tên hàng']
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
${table_lien_ket_kenh_ban}              //b[@class='ng-binding' and text()='Shopee']/ancestor::div[@ng-repeat='channelType in channelTypes']//tbody[@role="rowgroup"]
${label_lo_han_su_dung}                 //span[text()='Lô – hạn sử dụng']
${button_lo_date_dau_tien}              (//span[@class='serialNumb'])[1]
${table_the_kho_hang_lo_date}           //div[@kendo-window='myKendoWindow']//tbody[@role='rowgroup']
${button_close_the_kho}                 //div[preceding-sibling::span[text()='Thẻ kho']]/a/span[.='Close']
${table_KH_dat}                         (//td[@class='cell-total txtR onOrderReserved']/a)[last()]
${lable_tab_thong_tin_hh}               //span[.='Thông tin']
${button_xoa_hh}                        //a[@ng-click="DeleteProduct(dataItem)"]
${button_confirm_delete_hh}             (//button[@ng-enter="onConfirm()"])[last()]
# popup Liên kết hàng lên Tiki, Lazada, Shopee, Sendo
${link_hang_tren_kenh_ban}              //a[@ng-click="ShowSaleChanelLinksForm()"]
${checkbox_kenh_ban_lien_ket}            //div[@class="checkbox ng-scope"]//span[.=" {}"]
${textbox_chon_hh_tren_san}             //td[@class='tdProductName' and //span[text()=' {}']]/following-sibling::td[not(contains(@style,'none'))]//span[.='Chọn hàng liên kết']
${textbox_input_hh_tren_san}            //td[@class='tdProductName' and //span[text()=' {}']]/following-sibling::td[not(contains(@style,'none'))]//input
${table_lien_ket_hh_kv_san}             //*[@id="productMappingGrid"]/div[2]//tr
${label_goi_y_hh}                       //p[@class="txtB ng-binding"]
${button_close_popup_hh_kv_san}         (//span[@role="presentation"])[last()]