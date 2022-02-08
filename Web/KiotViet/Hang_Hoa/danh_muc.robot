*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Library           ExcelLibrary
Library           ImageHorizonLibrary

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
    wait until page finish loading
    wait until element is visible     productMappingGrid

Lọc tên shop trên popup kết hàng KV lên Tiki, Lazada, Shopee, Sendo
    [Arguments]    ${ten_shop}
    [Documentation]     NOTE: CHỈ dùng được với case chọn duy nhất 1 shop trên popup liên kết hàng trên Tiki, Lazada, Shopee, Sendo
    ${checkbox_kenh_ban_lien_ket_r}    replace string using regexp    ${checkbox_kenh_ban_lien_ket}    {}    ${ten_shop}
    wait element and click    ${checkbox_kenh_ban_lien_ket_r}
    wait until element is visible     //span[@class="icon-name item-between"][.=" ${ten_shop}"]
    wait until page finish loading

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

Xóa hàng hóa theo tên sản phẩm
    [Arguments]    ${ten_san_pham}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá    ${ten_san_pham}
    Click button xoá hàng hoá trên danh mục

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

Click button tạo sản phẩm lên sàn
    wait element and click      ${button_tao_san_pham_tren_san}
    wait until page finish loading
    FOR    ${i}    IN RANGE    3
        ${check}    run keyword and return status    wait until element is visible    ${text_box_tim_kiem_nghanh_hang}
        run keyword if    '${check}'=='False'    click element     ${button_tao_san_pham_tren_san}
        exit for loop if    ${check}
    END

Chọn ghành hàng sản phẩm trên sàn
    [Documentation]     Văn Phòng Phẩm > Sổ & Giấy Các Loại > Giấy Mỹ Thuật    hoặc Văn Phòng Phẩm > Bút Các Loại > Bút Chì
    [Arguments]    ${ten_ghanh_hang}
    wait element and input text     ${text_box_tim_kiem_nghanh_hang}    ${ten_ghanh_hang}
    wait until element is visible    ${label_hien_thi_ten_nghanh_hang}
    press keys      ${text_box_tim_kiem_nghanh_hang}    ENTER

Xác nhận nghành hàng
    wait element and click     ${button_xac_nhan_nghành_hang}
    wait until page finish loading

Thêm mô tả hàng hoá trên sàn
    [Arguments]    ${text}     # ĐOẠN text > 100 kí tự
    wait element and input text     ${textarea_mo_ta_hh}     ${text}

Chọn Brand cho hàng hoá
    [Arguments]    ${brand_name}
    wait element and click       ${listbox_brand}
    wait element and click       //li[text()='${brand_name}']

Nhập cân nặng sản phẩm
    [Arguments]    ${weight}
    wait element and input text    ${textbox_can_nang_sp}    ${weight}

Nhập chiều dài sản phẩm
    [Arguments]    ${length}
    wait element and input text    ${textbox_chieu_dai_sp}    ${length}

Nhập chiều rộng sản phẩm
    [Arguments]    ${width}
    wait element and input text    ${textbox_chieu_rong_sp}    ${width}

Nhập chiều cao sản phẩm
    [Arguments]    ${height}
    wait element and input text    ${textbox_chieu_cao_sp}    ${height}

upload ảnh sản phẩm
    [Arguments]    ${input_dri_file}
    wait until page finish loading
    choose file      ${label_upload_image}      ${input_dri_file}

Lưu và đăng bán sản phẩm
    wait element and click    ${button_luu_va_dang_ban}
    wait until page finish loading    30s
    wait until element is not visible     ${button_luu_va_dang_ban}

Kiểm tra message đăng bán hàng lên sàn thành công
    [Arguments]    ${check_msg}
    wait until page contains element     ${label_msg}
    element should contain    ${label_msg}    ${check_msg}

Sửa lại tên sản phẩm đăng lên sàn
    [Arguments]   ${ten_san_pham}
    wait element and input text    ${textbox_ten_hh_len_san}    ${ten_san_pham}

Chọn hàng hoá đầu tiên
    wait element and click    ${checkbox_hh_dau_tien}

Click thao tác
    mouse over    ${button_thao_tac}
    ${text}    wait element and get text    ${button_thao_tac}/parent::a/following-sibling::ul
    [Return]    ${text}

Chọn chức năng trên thao tác
    [Arguments]      ${ten_thao_tac}
    ${list_select_thao_tac_n}    replace string using regexp     ${list_select_thao_tac}    {}     ${ten_thao_tac}
    wait element and click      ${list_select_thao_tac_n}

Chọn bảng giá để xuất file
    [Arguments]    ${ten_bang_gia}
    mouse over    ${dropdown_list_bang_gia}
    wait element and click    ${dropdown_list_bang_gia}
    wait until element is visible    //li[@role='option' and .='${ten_bang_gia}']
    click element using js     //li[@role='option' and .='${ten_bang_gia}']
    wait element and click      ${button_xac_nhan_bang_gia}
    wait until element is not visible     ${button_xac_nhan_bang_gia}
    sleep    10s
#    wait until element is visible         ${text_da_tai_xuong}



Chọn hàng hóa theo tên hàng hóa
    [Arguments]    ${ten_hang_hoa}
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá      ${ten_hang_hoa}
    wait element and click                              ${checkbox_chon_san_pham_sau_khi_search}
    click element                                       ${button_X_xoa_tim_kiem}
    press keys                                          ${textbox_tim_kiem_hang_hoa}    ENTER

Xuất file mẫu Shopee
    [Arguments]    ${ten_bang_gia}
    Click thao tác
    Chọn chức năng trên thao tác        Xuất file mẫu Shopee
    Chọn bảng giá để xuất file          ${ten_bang_gia}

Lấy tên file excel tải về
    ${ten_file}     get text            ${ten_file.xlsx}
    ${ten_file}=    Remove String       ${ten_file}        .xlsx
    set test variable    ${ten_file}

Đọc file download
    [Arguments]     ${data_file}       ${sheet_name}
    Open Excel Document    ${data_file}    ${sheet_name}
    ${gia_hang_thuoc_bang_gia_b}       Read Excel Cell    6     11
    ${gia_hang_thuoc_bang_gia_a}       Read Excel Cell    7     11
    ${gia_hang_thuoc_bang_gia_a}=   convert to number    ${gia_hang_thuoc_bang_gia_a}
    ${gia_hang_thuoc_bang_gia_b}=   convert to number    ${gia_hang_thuoc_bang_gia_b}
    set test variable    ${gia_hang_thuoc_bang_gia_b}
    set test variable    ${gia_hang_thuoc_bang_gia_a}

Lấy giá bán của sản phẩm
    [Arguments]    ${ten_san_pham_a}    ${ten_san_pham_b}
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá      ${ten_san_pham_a}
    ${gia_sp_a}      get text        //td[text()='${ten_san_pham_a}']/following-sibling::td[@class='cell-total txtR ng-binding'][1]
    ${gia_sp_a}      remove string    ${gia_sp_a}       ,
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá      ${ten_san_pham_b}
    ${gia_sp_b}     get text           //td[text()='${ten_san_pham_b}']/following-sibling::td[@class='cell-total txtR ng-binding'][1]
    ${gia_sp_b}     remove string       ${gia_sp_b}     ,
    set test variable    ${gia_sp_a}
    set test variable    ${gia_sp_b}

Check export hàng hóa không thuộc bảng giá được chọn
    ${gia_sp_a}=    convert to number    ${gia_sp_a}
    ${gia_sp_b}=    convert to number    ${gia_sp_b}
    ${gia_sp_a_theo_bang_gia_a}=    evaluate    ${gia_sp_a}/2
    should be equal    ${gia_sp_a_theo_bang_gia_a}      ${gia_hang_thuoc_bang_gia_a}
    should be equal    ${gia_hang_thuoc_bang_gia_b}     ${gia_sp_b}

*** Variables ***
${url_hang_hoa_danh_muc}                ${web_url}/#/Products
${textbox_ten_hh_len_san}               //input[@ng-model='vm.productPushChannel.name']
${button_luu_va_dang_ban}               //a[@ng-enter='vm.saveAndPush()' and text()='Lưu và đăng bán']
${label_upload_image}                   //*[@id='file-upload']
${textbox_chieu_cao_sp}                 //input[@ng-model='vm.productPushChannel.height']
${textbox_chieu_rong_sp}                //input[@ng-model='vm.productPushChannel.width']
${textbox_chieu_dai_sp}                 //input[@ng-model='vm.productPushChannel.length']
${textbox_can_nang_sp}                  //input[@ng-model='vm.productPushChannel.weight']
${listbox_brand}                        //label[text()='Brand']/parent::div//span[@aria-owns='attributeDropDown_listbox']
${textarea_mo_ta_hh}                    //textarea[@placeholder='Thêm mô tả hàng hóa.....']
${button_xac_nhan_nghành_hang}          //a[.='Xác nhận']
${label_hien_thi_ten_nghanh_hang}       (//span[@class='k-state-default ng-scope'])[1]
${text_box_tim_kiem_nghanh_hang}        //*[@id='industry-autocomplete']
${button_tao_san_pham_tren_san}         //span[@data-original-title='Tạo sản phẩm lên sàn']
${button_onConfirm}                     (//button[.='Đồng ý'])[last()]
${label_msg}                            //div[@class='toast-message']
${button_cap_nhat_hh_luu}               //a[@ng-enter='SaveProduct()']
${button_cap_nhat_hh}                   //*[@id='tabstrip-1']/div[2]/a[.=' Cập nhật']
${textbox_sua_hh_ma_hang}               //input[@kv-valid-special-chars='Mã hàng']
${textbox_tim_kiem_hang_hoa}            //input[@placeholder='Theo mã, tên hàng' and @ng-model='filterQuickSearch'] | //input[@placeholder='Tìm kiếm theo item ID, mã hàng, tên hàng']
${radio_chon_lien_ket_kenh_ban}         //h3[@class='leftTitle cursor']/following-sibling::aside//label[.='{}']    #chọn loại hàng goá trên liên kết kênh bán
${menu_lien_ket_kenh_ban_box}           //article[@ng-show='channelTypes.length > 0']
${table_danh_sach_hang_hoa}             //*[@id='products']
${input_tim_kiem_hh}                    //input[@placeholder='Tìm kiếm tên hàng']
${label_input_gia_popup}                //label[@class='control-label ng-binding']
${textbox_cap_nhat_ten_hang_hoa}        //input[@kv-valid-special-chars='Tên hàng']
${input_ton_kho}                        //input[@ng-model='product.OnHand']
${input_gia_ban}                        //input[@ng-model='product.BasePrice']
#tab liên kết kênh bán
${tab_hh_lien_ket_kenh_ban}             //span[@class='k-link'][text()='Liên kết kênh bán']
${table_lien_ket_kenh_ban}              //b[@class='ng-binding' and text()='{}']/ancestor::div[@ng-repeat='channelType in channelTypes']//tbody[@role="rowgroup"]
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
${checkbox_hh_dau_tien}                 //*[@id="products"]/div[2]//tr[2]/td[2]/label/div
${button_thao_tac}                      //span[.='Thao tác']
${list_select_thao_tac}                 //span[.='Thao tác']/parent::a/following-sibling::ul/li/a[contains(text(),' {}')]
${button_xac_nhan_bang_gia}             //a[@ng-click='onExportProduct()' and text()='Xác nhận']
${dropdown_list_bang_gia}               //*[@id='export-multi-product-form']/div[1]//span[2]/span
${content_import_export}                (//*[@id='importExportContent'])[1]
${checkbox_chon_san_pham_sau_khi_search}               //tr[@class="k-alt k-master-row ng-scope k-master-state"]/td[@class="cell-check"]
${button_X_xoa_tim_kiem}                //div[@class='input-group-append dropdown']//i[@class="fal fa-times"]
${ten_file.xlsx}                //span[text()='Nhấn vào đây để tải xuống']/preceding-sibling::h5
${text_da_tai_xuong}                    //a[text()='Nhấn vào đây để tải xuống']