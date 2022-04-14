*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Đi đến 'Thiết lập giá'
    go to    ${url_thiet_lap_gia}
    wait until page finish loading

Thêm bảng giá
    ${ten_bang_gia}        Generate Random String      8       [LETTERS]
    Đi đến 'Thiết lập giá'
    wait element and click    ${button_them_bang_gia}
    input text    ${input_them_bang_gia}      ${ten_bang_gia}
    click element      ${button_luu}
    [Return]    ${ten_bang_gia}

Kiểm tra tồn tại tên bảng giá trong combobox
    [Arguments]    ${ten_bang_gia}
    click element                   ${input_combobox}
    page should contain element    //ul[@id='multiselectPriceBooks_listbox']//span[text()='${ten_bang_gia}']

Xóa bảng giá
    [Arguments]    ${ten_bang_gia}
    Đi đến 'Thiết lập giá'
    wait element and click    ${button_xoa_bang_gia_duy_nhat}
    wait element and click    ${input_combobox}
    scroll element into view         //ul[@id='multiselectPriceBooks_listbox']//span[text()='${ten_bang_gia}']
    wait element and click           //ul[@id='multiselectPriceBooks_listbox']//span[text()='${ten_bang_gia}']
    Mở thiết lập sửa bảng giá
    wait element and click    ${button_xoa_bang_gia}
    wait element and click    ${button_dong_y_popup}
    wait until page finish loading

Verify bảng giá đã được xóa
    [Arguments]    ${ten_bang_gia}
    click element    ${input_combobox}
    page should not contain element    ${ten_bang_gia}

Clear Text Field
  [Arguments]  ${inputField}
  press keys  ${inputField}  CTRL+a+BACKSPACE

Sửa tên bảng giá và verify update bảng giá trong combobox
    ${ten_bang_gia_da_sua}      generate random string    8     [LETTERS]
    Wait Element And Click    ${button_sua_bang_gia}
    wait until element is visible    ${input_ten_bang_gia}
    Clear Text Field    ${input_ten_bang_gia}
    input text    ${input_ten_bang_gia}     ${ten_bang_gia_da_sua}
    Wait Element And Click      ${button_luu}
    Wait Element And Click      ${input_combobox}
    page should contain element    //ul[@id='multiselectPriceBooks_listbox']//span[text()='${ten_bang_gia_da_sua}']
    [Return]    ${ten_bang_gia_da_sua}

Sửa giá trị bảng giá và verify update bảng giá
    [Arguments]     ${ten_bang_gia}
    Wait Element And Click    ${button_sua_bang_gia}
    Wait Element And Click    ${tab_thiet_lap_nang_cao}
    Wait until page finish loading
    Click element using JS    //span[text()='---Chọn bảng giá---']
    Wait Element And Click    ${option_gia_von}
    input text    ${input_gia_ban_thay_doi}      50
    Wait Element And Click    ${button_%}
    Wait Element And Click    ${button_luu}
    wait until page finish loading
    Wait Element And Click    ${button_sua_bang_gia}
    Wait Element And Click    ${tab_thiet_lap_nang_cao}
    page should contain element    //span[@class='k-input ng-scope' and text()='Giá vốn']
    Wait Element And Click    ${button_bo_qua}

Sửa tên bảng giá, verify update bảng giá và xóa bảng giá vừa tạo
    ${ten_bang_gia_da_sua}        Sửa tên bảng giá và verify update bảng giá trong combobox
    Sửa giá trị bảng giá và verify update bảng giá      ${ten_bang_gia_da_sua}
    Xóa bảng giá                                        ${ten_bang_gia_da_sua}
    [Return]    ${ten_bang_gia_da_sua}

Tìm kiếm hàng hóa
    [Arguments]    ${ten_hang_hoa}
    input text     ${input_tim_kiem_hh}       ${ten_hang_hoa}
    press keys     ${input_tim_kiem_hh}       ENTER

Chọn giá của hàng hóa
    [Arguments]    ${ten_hang_hoa}
    wait element and click   //td[@class="cell-total cell-total--input" and preceding-sibling::td/span[normalize-space()='${ten_hang_hoa.strip()}']]/input

Lấy giá mới của hàng hóa
    ${gia_moi_hang_hoa}    get text    ${label_input_gia_popup}
    [Return]    ${gia_moi_hang_hoa}

Xóa bộ lọc bảng giá
    [Arguments]    ${bang_gia}
    wait element and click    //span[preceding-sibling::span[text()='${bang_gia}']]
    wait until page finish loading

Thêm bộ lọc bảng giá
    [Arguments]    ${bang_gia}
    input text    ${input_them_bo_loc_pricebook}    ${bang_gia}
    press keys    ${input_them_bo_loc_pricebook}    ENTER
    wait until page finish loading

Mở thiết lập sửa bảng giá
    click element    ${button_sua_bang_gia}
    wait until page finish loading

Mở tab thiết lập nâng cao
    click element    ${tab_thiet_lap_nang_cao}
    wait until page finish loading

Lấy giá bán thay đổi trong thiết lập giá
    ${value}    execute javascript get text    //input[@ng-model='pricebook.CalcValue']
    [Return]    ${value}

Lấy giá đồng bộ
    [Arguments]    ${ten_san_pham}
    click element    //td[preceding-sibling::td/span[text()='${ten_san_pham}']]/input[@ng-model='dataItem.Pb1']
    wait until page finish loading
    ${value}    get text            ${label_gia_moi}
    ${value}    replace string      ${value}            [       ${EMPTY}
    ${value}    replace string      ${value}            ]       ${EMPTY}
    [Return]    ${value}

Thiết lập giá bán tăng theo bảng giá
    [Arguments]    ${bang_gia}  ${so_tien_tang}
    click element    ${input_bang_gia_thiet_lap}
    wait element and click    //ul[@aria-hidden='false']/li[text()='Giá vốn']
    click element    ${option_gia_ban_tang}
    click element    ${option_gia_ban_vnd}
    input text    ${input_gia_ban_thay_doi}    ${so_tien_tang}

Lưu thiết lập sửa bảng giá
    click element    ${button_luu_sua_bang_gia}
    wait until page finish loading
    run keyword and ignore error    click element    ${button_dong_y_popup}
    wait until page finish loading

Tìm kiếm tên hàng trong thiết lập giá
    [Arguments]    ${ten_hang_hoa}
    ${count}    get element count    ${input_tim_kiem_ten_hang}
    run keyword if    '${count}' == '1'     run keywords
    ...     input text    ${input_tim_kiem_ten_hang}    ${ten_hang_hoa}
    ...     AND
    ...     press keys    ${input_tim_kiem_ten_hang}    ENTER
    wait until page finish loading

Xóa hàng hóa đầu tiên trong bảng giá
    click element    ${icon_xoa_hang_hoa_dau_tien}
    click element    ${button_dong_y_popup}
    wait until page finish loading

Thêm mới hàng hóa vào bảng giá
    [Arguments]    ${ten_hang_hoa}
    Tìm kiếm tên hàng trong thiết lập giá       ${ten_hang_hoa}
    ${count}    get element count               //td[following-sibling::td/span[text()='${ten_hang_hoa}']]/a[@title='Xóa']/i
    run keyword if    '${count}' == '0'         run keywords
    ...     input text    ${input_them_hang_hoa}    ${ten_hang_hoa}
    ...     AND
    ...     wait until page contains element    ${input_suggestion}     15s
    ...     AND
    ...     press keys    ${input_them_hang_hoa}    ENTER
    wait until page finish loading

Xóa hàng hóa trong bảng giá
    [Arguments]    ${ten_hang_hoa}
    Tìm kiếm tên hàng trong thiết lập giá       ${ten_hang_hoa}
    ${count}    get element count               //td[following-sibling::td/span[text()='${ten_hang_hoa}']]/a[@title='Xóa']/i
    run keyword if    '${count}' == '1'         run keywords
    ...     click element    //td[following-sibling::td/span[text()='${ten_hang_hoa}']]/a[@title='Xóa']/i
    ...     AND
    ...     click element    ${button_dong_y_popup}
    wait until page finish loading

Chọn bảng giá trong dropdown-list bảng giá
    [Arguments]                     ${ten_bang_gia}
    click element                   ${input_them_bo_loc_pricebook}
    scroll element into view        //div[@class='k-list-scroller']//span[text()='${ten_bang_gia}']
    click element                   //div[@class='k-list-scroller']//span[text()='${ten_bang_gia}']

Check mặc định hiển thị bảng giá chung
    Đi đến 'Thiết lập giá'
    page should contain element     ${tag_bang_gia_chung}

Check bảng giá còn hiệu lực
    [Arguments]                     ${ten_bang_gia}
    click element                   ${input_them_bo_loc_pricebook}
    page should contain element     //span[@ng-class="{txtRed : false}"][text()='${ten_bang_gia}']

Check dropdown-list sắp xếp theo thứ tự alpha beta
    ${list_A}                       create list
    ${list_B}                       create list
    FOR     ${i}     IN RANGE        10
            click element                   ${input_them_bo_loc_pricebook}
            ${check}   run keyword and return status       page should contain element     //ul[@id='multiselectPriceBooks_listbox']/child::li[@data-offset-index='${i}']/span
            exit for loop if    '${check}'=='False'
            ${ten_bang_gia}    get text     //ul[@id='multiselectPriceBooks_listbox']/child::li[@data-offset-index='${i}']/span
            append to list    ${list_A}         ${ten_bang_gia}
    END
    ${list_B}       copy list       ${list_A}
    sort list                       ${list_B}
    lists should be equal           ${list_A}       ${list_B}

Click sửa bảng giá
    wait element and click    ${button_edit_price_book}
    wait until element is visible    ${tabbut_pham_vi_ap_dung}

Click phạm vi áp dụng
    wait element and click    ${tabbut_pham_vi_ap_dung}

Xoá chi nhánh tại sửa bảng giá
    wait element and click    ${button_close_branch_edit}

Chọn chi nhánh tại sửa bảng giá
    [Arguments]    ${ten_chi_nhanh}
    wait element and click              ${listbox_edit_branch}
    wait element and input text         ${listbox_edit_branch}/input    ${ten_chi_nhanh}
    wait until element is visible       (//li[.='${ten_chi_nhanh}'])[last()]
    press keys                          ${listbox_edit_branch}/input    ENTER

Lưu thông tin sửa bảng giá
    wait element and click    ${button_luu_bang_gia}
    wait until element is not visible    ${button_luu_bang_gia}

*** Variables ***
${url_thiet_lap_gia}                ${web_url}/#/PriceBook
${input_tim_kiem_hh}                //input[@placeholder="Tìm kiếm tên hàng"]
${label_input_gia_popup}            //label[@class="control-label ng-binding"]
${input_them_bo_loc_pricebook}      //input[contains(@aria-owns,'multiselectPriceBooks')]
${button_sua_bang_gia}              //a[@title='Sửa bảng giá']
${tab_thiet_lap_nang_cao}           //a[text()='Thiết lập nâng cao']
${option_gia_ban_tang}              //section[contains(@class,'addPriceBook')]//a[text()='+']
${option_gia_ban_giam}              //section[contains(@class,'addPriceBook')]//a[text()='-']
${input_bang_gia_thiet_lap}         //span[@aria-owns='ParrentPriceBook_listbox' and @aria-expanded='false']
${option_gia_ban_vnd}               //kv-toggle[@ng-model='pricebook.CalcValueType']/a[text()='VND']
${option_gia_ban_percent}           //kv-toggle[@ng-model='pricebook.CalcValueType']/a[text()='%']
${button_luu_sua_bang_gia}          //a[text()='Lưu (F9)']
${button_dong_y_popup}              (//button[@ng-enter="onConfirm()"])[last()]
${button_bo_qua_popup}              (//button[@ng-enter="onCancel()"])[last()]
${input_gia_ban_thay_doi}           //input[@ng-model='pricebook.CalcValue']
${label_gia_moi}                    //label[contains(text(),'Giá mới')]/span
${input_tim_kiem_ten_hang}          //tr[not(@style='display: none;')]//input[@placeholder='Tìm kiếm tên hàng']
${icon_xoa_hang_hoa_dau_tien}       (//a[@title='Xóa']/i)[1]
${input_them_hang_hoa}              //input[@placeholder='Thêm hàng hóa vào bảng giá']
${input_suggestion}                 //li[@suggestion]
${tag_bang_gia_chung}               //span[@unselectable='on'][text()='Bảng giá chung']
${button_them_bang_gia}             //i[@class='far fa-plus-circle']
${button_luu}                       //a[text()='Lưu (F9)']
${input_them_bang_gia}              //input[@ng-model='pricebook.Name']
${input_combobox}                   //div[@class='k-multiselect-wrap k-floatwrap']
${button_xoa_bang_gia}              //a[text()='Xóa']
${button_xoa_bang_gia_duy_nhat}     //li[@class='k-button ng-scope']//following-sibling::span
${input_ten_bang_gia}               //div[@class='form-group ng-scope']/div[@class='form-wrap']/input
${option_gia_von}                   //li[text()='---Chọn bảng giá---']//following-sibling::li[text()='Giá vốn']
${button_%}                         //div[@class='form-wrap']//a[text()='%']
${button_bo_qua}                    //div[@class='kv-window-footer']/a[text()='Bỏ qua']
${icon_dropdownlist_gia_ban}        //label[text()='Giá bán =']/following-sibling::div//span[text()='select']
${button_edit_price_book}           //a[@ng-click='EditPriceBook()']
${tabbut_pham_vi_ap_dung}           //a[.='Phạm vi áp dụng']
${button_close_branch_edit}         //label[text()='Chi nhánh']/ancestor::aside/following-sibling::div//span[@class="k-icon k-i-close"]
${listbox_edit_branch}              //label[text()='Chi nhánh']/ancestor::aside/following-sibling::div//div[@class="k-multiselect-wrap k-floatwrap"]
${button_luu_bang_gia}              //a[@ng-click="savePriceBook()"][text()='Lưu (F9)']
${button_edit_price_book}           //a[@ng-click='EditPriceBook()']
${tabbut_pham_vi_ap_dung}           //a[.='Phạm vi áp dụng']
${button_close_branch_edit}         //label[text()='Chi nhánh']/ancestor::aside/following-sibling::div//span[@class="k-icon k-i-close"]
${listbox_edit_branch}              //label[text()='Chi nhánh']/ancestor::aside/following-sibling::div//div[@class="k-multiselect-wrap k-floatwrap"]
${button_luu_bang_gia}              //a[@ng-click="savePriceBook()"][text()='Lưu (F9)']



