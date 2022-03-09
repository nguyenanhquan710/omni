*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Library         ../../../Common/Lib/number.py
*** Keywords ***
Đi đến 'Danh mục'
    go to   ${url_hang_hoa_danh_muc}
    wait until page finish loading

Click button Thêm mới
    wait element and click      ${button_the_moi}
    wait until element is visible      ${textbox_ma_hang}

Nhập giá trị tồn kho
    [Arguments]    ${so_luong_ton_kho}
    wait element and input text    ${input_ton_kho}    ${so_luong_ton_kho}

Nhập giá bán
    [Arguments]    ${gia_ban}
    wait element and input text    ${input_gia_ban}    ${gia_ban}

Nhập mã hàng hoá
    [Arguments]    ${ma_hh}
    clear element text      ${textbox_ma_hang}
    wait element and input text      ${textbox_ma_hang}     ${ma_hh}

Nhập tên hàng hoá
    [Arguments]    ${ten_hh}
    wait element and input text      ${textbox_ten_hang}    ${ten_hh}

Tạo nhóm hàng hoá mới
    [Documentation]     tạo nhóm hh mới bằng UI
    [Arguments]     ${ten_nhom_hang}     ${ten_nhom_cha}=no
    wait element and click      ${button_them_nhom_hang}
    Điền tên nhóm hh mới     ${ten_nhom_hang}
    run keyword if     '${ten_nhom_cha}'!='no'     Chọn nhóm hàng cha cho nhóm hàng mới      ${ten_nhom_cha}
    wait element and click     ${button_luu_nhom_hang}

Điền tên nhóm hh mới
    [Arguments]     ${ten_nhom_hang}
    wait element and input text      ${textbox_ten_nhom_hang_moi}      ${ten_nhom_hang}

Lưu tên nhóm hàng mới
    wait element and click     ${button_luu_nhom_hang}

Chọn nhóm hàng cha cho nhóm hàng mới
    [Arguments]    ${ten_nhom_cha}
    mouse over     ${slectbox_nh_cha}
    wait element and click      ${slectbox_nh_cha}
    wait element and click     (//li[.='${ten_nhom_cha}'])[1]

Chọn nhóm hàng hoá
    [Arguments]      ${ten_nhom_hang}
    mouse over    ${selectbox_nhom_hang}
    wait element and click    ${selectbox_nhom_hang}
    wait element and click      (//li[.='${ten_nhom_hang}'])[last()]

Chọn thương hiệu
    [Arguments]      ${ten_thuong_hieu}
    mouse over    ${selectbox_thuong_hieu}
    wait element and click    ${selectbox_thuong_hieu}
    wait element and click      (//li[.='${ten_thuong_hieu}'])[last()]

Nhập giá vốn
    [Arguments]    ${gia_von}
    wait element and input text      ${textbox_gia_von}    ${gia_von}

Upload ảnh hàng hoá
    [Arguments]      ${dir}      # ex:      D:/dowload/Na_sinh.jpg
    choose file      ${button_upload_img}      ${dir}

Lưu hàng hoá vừa tạo
    wait element and click      ${button_luu_hh}
    wait until page finish loading

Kiểm tra message thông báo thành công
    [Arguments]     ${message}
    wait until page contains element    (${check_msg_success})[1]
    wait until keyword succeeds      3x     1s    element should contain     (${check_msg_success})[1]     ${message}

Kiểm tra message thông báo lỗi
    [Arguments]    ${message}
    wait until page contains element    (${check_msg_error})[1]
    wait until keyword succeeds      3x     1s     element should contain     (${check_msg_error})[1]     ${message}

Tìm kiếm hàng hoá trên trang danh mục hàng hoá
    [Documentation]   tìm theo tên hàng hoá hoặc mã hàng hoá, NOTE: nên tìm bằng mã sản phẩm để cho 1 kết quả duy nhất
    [Arguments]    ${ten_san_pham}
    wait until page finish loading
    wait element and input text    ${textbox_tim_kiem_hang_hoa}     ${ten_san_pham}
    press keys    ${textbox_tim_kiem_hang_hoa}    ENTER
    wait until page finish loading
#    ${check}    run keyword and return status    wait until element is visible    //strong[@class='ng-binding'][.='${ten_san_pham}'] | //h3[@class='title ng-binding'][text()='${ten_san_pham}']    timeout=10s
#    run keyword if    '${check}'=='False'    wait element and click     //td/span[normalize-space(text())='${ten_san_pham}'] | //td[normalize-space(text())='${ten_san_pham}']

Kiểm tra thông tin hàng hoá
    [Arguments]      ${ma_hh}     ${ten_hh}     ${nhom_hh}    ${thuong_hieu}    ${gia_ban}    ${gia_von}     ${ton_kho}     ${mo_ta}=no
    wait until page finish loading
    ${gia_ban}    format_vnd_price    ${gia_ban}
    ${gia_von}    format_vnd_price    ${gia_von}
    page should contain element     //h3[text()='${ten_hh}']
    page should contain element     //strong[text()='${ma_hh}']
    page should contain element     //div[text()='${nhom_hh}']
    page should contain element     //div[text()='${thuong_hieu}']
    page should contain element     //div[text()='${gia_ban}']
    page should contain element     //div[text()='${gia_von}']
    page should contain element     //td[text()='${ton_kho}']
    ${check_mota}    run keyword and return status    element should contain    ${label_mo_ta_hh}     ${mo_ta}
    run keyword if    '${check_mota}'=='False' and '${mo_ta}'!='no'    Fail    Sai mô tả hàng hoá

Xoá hàng hoá vừa tạo
    [Documentation]     Xoá = UI
    wait element and click    ${button_xoa_hh}
    wait element and click     ${button_confirm_yes}

Đồng ý mã hàng chứa kí tự đặc biệt
    wait element and click     ${button_confirm_yes}
    wait until element is not visible     ${button_confirm_yes}
    wait until page finish loading

Đóng popup tạo hàng hoá
    wait element and click    ${button_close_add_goods}
    wait until element is not visible      ${button_close_add_goods}

Click button Cập nhật hh
    wait element and click     ${button_cap_nhat_hh}
    wait until element is visible      ${textbox_ma_hang}

Click thêm Thuộc tính
    run keywords     wait until element is visible      ${unit_thuoc_tinh}    AND    mouse over    ${unit_thuoc_tinh}    AND    click element     ${unit_thuoc_tinh}
    wait element and click     ${button_them_thuoc_tinh}

Chọn Thuộc tính và nhập giá trị
    [Arguments]     ${ten_thuoc_tinh}    @{ten_thuoc_tinh_con}
    ${sl_tt}    get length     ${ten_thuoc_tinh_con}
    run keywords     wait until element is visible    ${slecbox_chon_thuoc_tinh}    AND    mouse over     ${slecbox_chon_thuoc_tinh}    AND    click element     ${slecbox_chon_thuoc_tinh}
    wait element and click     //li[.='${ten_thuoc_tinh}']
    wait until element is visible     //span[text()='${ten_thuoc_tinh}']
    FOR     ${i}    IN RANGE    ${sl_tt}
        wait element and input text      ${textbox_inpput_thuoc_tinh}     ${ten_thuoc_tinh_con[${i}]}
        press keys      ${textbox_inpput_thuoc_tinh}    ENTER
        ${check}    run keyword and return status    wait until element is visible     //span[.='${ten_thuoc_tinh_con[${i}]}']
        run keyword if    '${check}'=='False'    click element    //span[.='Thêm hàng hóa']
        wait until element is visible      //td[text()='${ten_thuoc_tinh_con[${i}]}']
    END

Click thêm đơn vị tính
    wait element and click     ${unit_don_vi_tinh}
    wait until element is visible     ${textbox_don_vi_co_ban}

Nhập tên đơn vị cơ bản
    [Arguments]    ${don_vi_tinh}    # đơn vị của hàng hoá như: Hộp, Lốc, Thùng
    wait element and input text      ${textbox_don_vi_co_ban}    ${don_vi_tinh}

Thêm đơn vị
    wait element and click     ${button_them_dv_tinh}

Nhập tên đơn vị
    [Arguments]     ${ten_don_vi_tinh}
    wait element and input text     ${textbox_ten_dvt}     ${ten_don_vi_tinh}

Nhập giá trị quy đổi
    [Arguments]     ${ten_don_vi_tinh}
    wait element and input text     ${textbox_gt_quy_doi}    ${ten_don_vi_tinh}

Click thêm mô tả chi tiết cho hh
    Wait Element And Click      ${label_mo_ta_chi_tiet}

Nhập nội dung mô tả
     [Arguments]     ${mo_ta}
     wait until element is visible     ${textarea_mo_ta}
     select frame    ${iframe_mo_ta}
     press keys      ${textarea_mo_ta}    ${mo_ta}
     unselect frame
     click element     ${label_thong_tin}

Click Ngừng kinh doanh
    Wait Element And Click                  ${button_ngung_kinh_doanh}
    wait element and click                  ${button_dong_y}
    wait until element is not visible       ${button_dong_y}
*** Variables ***
${url_hang_hoa_danh_muc}                        ${web_url}/#/Products
${button_the_moi}                               //a[@ng-click="AddProduct(pTypeValue.Purchased)"]
${textbox_ma_hang}                              //input[@kv-valid-special-chars="Mã hàng"]
${input_ton_kho}                                //input[@ng-model='product.OnHand']
${input_gia_ban}                                //input[@ng-model='product.BasePrice']
${textbox_ma_hang}                              //input[@kv-valid-special-chars='Mã hàng']
${textbox_ten_hang}                             //input[@kv-valid-special-chars='Tên hàng']
${selectbox_nhom_hang}                          (//span[@class="k-icon k-i-arrow-s"])[6]
${button_them_nhom_hang}                        //a[@title="Thêm nhóm hàng"]
${textbox_ten_nhom_hang_moi}                    //input[@id="idCategorySearchTerm"]
${slectbox_nh_cha}                              //label[text()='Nhóm cha']/following-sibling::div//span[@class="k-select"]
${button_luu_nhom_hang}                         //a[@ng-click="saveCategory()"]
${button_upload_img}                            //input[@id="new-files"]
${selectbox_thuong_hieu}                        //span[.='---Chọn thương hiệu---']
${textbox_gia_von}                              //input[@ng-model="product.Cost"]
${button_luu_hh}                                //a[@ng-click="SaveProduct()"]
${check_msg_success}                            //div[@class="toast toast-success"]
${textbox_tim_kiem_hang_hoa}                    //input[@placeholder='Theo mã, tên hàng' and @ng-model='filterQuickSearch'] | //input[@placeholder='Tìm kiếm theo item ID, mã hàng, tên hàng']
${button_xoa_hh}                                //a[@ng-click="DeleteProduct(dataItem)"]
${button_confirm_yes}                           (//button[@ng-enter="onConfirm()"])[last()]
${check_msg_error}                              //div[@class="toast-message"]
${button_close_add_goods}                       //span[.='Thêm hàng hóa']/following-sibling::div/a/span[.='Close']
${button_cap_nhat_hh}                           (//a[@ng-click="UpdateProduct(dataItem)"])[1]
${unit_thuoc_tinh}                              //h3[@ng-click="activeVariant()"]/a[.='Thuộc tính ']
${button_them_thuoc_tinh}                       //button[text()='Thêm thuộc tính']
${slecbox_chon_thuoc_tinh}                      //span[.='Chọn thuộc tính...']/following-sibling::span
${textbox_inpput_thuoc_tinh}                    //input[@ng-model='newTag.text']
${unit_don_vi_tinh}                             //a[.='Đơn vị tính ']
${textbox_don_vi_co_ban}                        //label[.='Đơn vị cơ bản']/following-sibling::div//input
${button_them_dv_tinh}                          //button[@ng-click="addMoreUnit()" and text()='Thêm đơn vị']
${textbox_ten_dvt}                              //span[.='Tên đơn vị']/ancestor::tr/following-sibling::tr//input[@id='idSuggestProductNameSearchTerm']
${textbox_gt_quy_doi}                           //span[.='Giá trị quy đổi']/ancestor::tr/following-sibling::tr//input[@ng-model='item.ConversionValue']
${textbox_gia_ban_dvt}                          //span[.='Giá bán']/ancestor::tr/following-sibling::tr//input[@id='iptBasePrice_0']
${button_tao_tt_moi}                            //li[.='+ Tạo thuộc tính mới']
${textbox_ten_thuoc_tinh}                       //input[@ng-model="attribute.Name"]
${buuton_luu_thuoc_tinh}                        (//a[@ng-click="save()"])[1]
${label_mo_ta_chi_tiet}                         //a[text()='Mô tả chi tiết']
${label_thong_tin}                              //a[text()='Thông tin']
${textarea_mo_ta}                               //td[@class='k-editable-area']|//body[@autocorrect]
${iframe_mo_ta}                                 //iframe[@title="Editable area. Press F10 for toolbar."]
${label_mo_ta_hh}                               //div[@class="form-control-static"]/p
${button_ngung_kinh_doanh}                      //a[text()=' Ngừng kinh doanh']
${button_dong_y}                                //a[@ng-click="onSave()"]