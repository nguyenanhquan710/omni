*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        ../../../Common/Lib/common_keywords.robot
Library         ../../../Common/Lib/number.py

*** Keywords ***
Đi đến trang 'đặt hàng'
    go to   ${url_giao_dich_dat_hang}
    wait until page finish loading

Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    FOR    ${i}    IN RANGE    3
        ${check}    run keyword and return status    wait element and click    ${button_kvopenSyncSalesChannel}
        run keyword if    '${check}'=='False'    reload page
        wait until page finish loading
        exit for loop if    ${check}
        run keyword if    '${i}'=='2'    fail     Nút đồng bộ đơn lỗi không hiển thị trên giao diện trang đặt hàng
    END

Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    wait element and click    ${button_close_oder_errors}
    wait until element is not visible    ${button_close_oder_errors}

Tìm kiếm đơn đặt hàng lỗi theo mã đặt hàng
     [Arguments]    ${ma_dh_kv}    #    ${ma_dh_kv}= mã đơn đặt hàng
     Wait Element And Input Text    ${text_box_tim_kiem_theo_ma_dat_hang}    ${ma_dh_kv}
     press keys    ${text_box_tim_kiem_theo_ma_dat_hang}    ENTER
     wait until page finish loading
     wait until element is visible      //strong[text()="${ma_dh_kv}"]

Tìm đơn đặt hàng lỗi theo tên hoặc mã hàng hoá
    [Arguments]    ${ten_ma_hang_hoa}
    wait element and input text      ${textbox_tim_theo_ten_ma_hang_hoa}    ${ten_ma_hang_hoa}
    press keys    ${textbox_tim_theo_ten_ma_hang_hoa}    ENTER
    wait until page finish loading

Tìm kiếm đơn hàng theo mã phiếu đặt
    [Arguments]    ${ma_phieu_dat_hang}
    Wait Element And Input Text    ${textbox_tim_kiem_phieu_dat_hang}    ${ma_phieu_dat_hang}
    press keys    ${textbox_tim_kiem_phieu_dat_hang}    ENTER
    wait until element is visible    //strong[@class='ng-binding'][text()='${ma_phieu_dat_hang}']    timeout=10s
    ${results}    wait element and get text    ${table_ket_qua_tim_kiem}
    wait until page finish loading
    log    ${results}
    [Return]    ${results}

Kiểm tra đơn hàng không tồn tại
    [Arguments]    ${ma_phieu_dat_hang}
    Wait Element And Input Text    ${textbox_tim_kiem_phieu_dat_hang}    ${ma_phieu_dat_hang}
    press keys    ${textbox_tim_kiem_phieu_dat_hang}    ENTER
    ${visible}  run keyword and return status    wait until element is visible    //strong[@class='ng-binding'][text()='${ma_phieu_dat_hang}']    timeout=10s
    run keyword if    '${visible}'=='True'     fail    đơn hàng đồng bộ lên kv

Xoá đơn đặt hàng trên KV
    [Arguments]    ${ma_phieu_dat_hang}
    Đi đến trang 'đặt hàng'
    ${res}    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
    Wait Element And Click    ${button_huy_phieu_dat_hang}
    wait element and click    ${button_dong_y}
    wait until page finish loading

Chọn filter 'Đã hủy'
    wait element and click    ${check_box_da_huy}

Kiểm tra giá trị mã đặt hàng
    [Arguments]    ${ma_dh}
    ${text}     wait element and get text    ${label_ma_dat_hang}
    should be equal as strings     ${text}      ${ma_dh}

Kiểm tra giá trị tên khách hàng
    [Arguments]    ${ten_kh}
    FOR    ${i}    IN RANGE    3
        ${text}     wait element and get text    ${label_ten_khach_hang}
        ${check}    run keyword and return status    should be equal as strings     ${text}      ${ten_kh}
        exit for loop if    '${check}'=='True'
        sleep    1s
    END

Kiểm tra giá trị người nhận
    [Arguments]    ${nguoi_nhan}
    ${text}     get inner text     ${label_nguoi_nhan}
    should be equal as strings     ${text}      ${nguoi_nhan}

Kiểm tra giá trị điện thoại
    [Arguments]    ${dien_thoai}
    ${text}     get inner text    ${label_dien_thoai}
    should be equal as strings     ${text}      ${dien_thoai}

Kiểm tra giá trị địa chỉ
    [Arguments]    ${dia_chi}
    ${text}     get inner text    ${label_dia_chi}
    should be equal as strings     ${text}      ${dia_chi}

Kiểm tra giá trị khu vực
    [Arguments]    ${khu_vuc}
    ${text}     get inner text    ${label_khu_vuc}
    should be equal as strings     ${text}      ${khu_vuc}

Kiểm tra giá trị phường xã
    [Arguments]    ${phuong_xa}
    ${text}     get inner text    ${label_phuong_xa}
    should be equal as strings     ${text}      ${phuong_xa}

Kiểm tra trạng thái đơn hàng
    [Arguments]    ${trang_thai}
    ${text}    get inner text    ${label_trang_thai}
    should be equal as strings     ${text}      ${trang_thai}

Kiểm tra tổng số lượng của đơn hàng
    [Arguments]    ${tong_so_luong}
    ${text}     wait element and get text    ${label_tong_so_luong}
    should be equal as strings     ${text}      ${tong_so_luong}

Kiểm tra tổng tiền hàng của đơn hàng
    [Arguments]    ${tong_tien_hang}
    ${tong_tien_hang}  format vnd price    ${tong_tien_hang}
    ${text}     wait element and get text    ${label_tong_tien_hang}
    should be equal as strings     ${text}      ${tong_tien_hang}

Kiểm tra giảm giá của đơn hàng
    [Arguments]    ${giam_gia}
    ${giam_gia}  format vnd price    ${giam_gia}
    ${text}     wait element and get text    ${label_giam_gia_phieu_dat}
    should be equal as strings     ${text}      ${giam_gia}

Kiểm tra tổng giá của đơn hàng
    [Arguments]    ${tong_gia}
    ${tong_gia}  format vnd price    ${tong_gia}
    ${text}     wait element and get text    ${label_tong_cong}
    should be equal as strings     ${text}      ${tong_gia}

Kiểm tra số tiền khách đã trả của đơn hàng
    [Arguments]    ${tien_kh}
    ${tien_kh}  format vnd price    ${tien_kh}
    ${text}     wait element and get text    ${label_khach_da_tra}
    should be equal as strings     ${text}      ${tien_kh}

Kiểm tra thông tin số lượng đặt hàng, tiền hàng
    [Arguments]    ${ten_hang}    ${so_luong}    ${don_gia}    ${giam_gia}=0
    wait until element is visible      ${xpath_thong_tin_don_hang}
    ${result}    get text    ${xpath_thong_tin_don_hang}
    #kiểm tra thông tin hàng hoá
    ${don_gia}    convert to integer    ${don_gia}
    ${giam_gia}    convert to integer    ${giam_gia}
    ${don_gia_r}    format_price    ${don_gia}
    ${giam_gia_r}    format price    ${giam_gia}
    should contains     ${result}    ${ten_hang}    ${so_luong}    ${don_gia_r}
    #kiểm tra giảm giá
    ${giam_gia_web}    get text    ${label_giam_gia_phieu_dat}
    should be equal as strings    ${giam_gia_web}    ${giam_gia_r}
    #kiểm tra tiền hàng
    ${tong_tien}    get text     ${label_tong_cong}
    ${tong_don_gia}    evaluate     ${don_gia}-${giam_gia}
    ${tong_don_gia}    format price    ${tong_don_gia}
    should be equal as strings    ${tong_tien}    ${tong_don_gia}

Kiểm tra danh sách hàng hóa trong đơn hàng
    [Arguments]    ${list_ma_hang}  ${list_ten_hang}  ${list_so_luong}  ${list_don_gia}  ${list_giam_gia}  ${list_gia_ban}  ${list_thanh_tien}
    ${length}   get length    ${list_ma_hang}
    FOR    ${index}      IN RANGE    ${length}
        ${don_ban}       format vnd price    ${list_don_gia[${index}]}
        ${gia_ban}       format vnd price    ${list_gia_ban[${index}]}
        ${thanh_tien}    format vnd price    ${list_thanh_tien[${index}]}
        wait until page contains element    //td[preceding-sibling::td/a[text()='${list_ma_hang[${index}]}'] and text()='${list_ten_hang[${index}]}' and position()=(//th[@data-title='Tên hàng']/@data-index)+1]
        wait until page contains element    //td[preceding-sibling::td/a[text()='${list_ma_hang[${index}]}'] and text()='${list_so_luong[${index}]}/' and position()=(//th[@data-title='Số lượng']/@data-index)+1]
        wait until page contains element    //td[preceding-sibling::td/a[text()='${list_ma_hang[${index}]}'] and text()='${don_ban}' and position()=(//th[@data-title='Đơn giá']/@data-index)+1]
        wait until page contains element    //td[preceding-sibling::td/a[text()='${list_ma_hang[${index}]}'] and text()='${list_giam_gia[${index}]}' and position()=(//div[@id='tblsub']//th[@data-title='Giảm giá']/@data-index)+1]
        wait until page contains element    //td[preceding-sibling::td/a[text()='${list_ma_hang[${index}]}'] and text()='${gia_ban}' and position()=(//div[@id='tblsub']//th[@data-title='Giá bán']/@data-index)+1]
        wait until page contains element    //td[preceding-sibling::td/a[text()='${list_ma_hang[${index}]}'] and text()='${thanh_tien}' and position()=(//div[@id='tblsub']//th[@data-title='Thành tiền']/@data-index)+1]
    END

Click đồng bộ đơn hàng lỗi
    [Documentation]      DÙNG Được cho cả case đơn hàng và case hoá đơn
    Click Element    (${button_dong_bo_lai})[1]
    wait until page finish loading

Chọn filter kênh bán liên kết trong danh sách lỗi
    [Arguments]    ${ten_shop}
    wait element and click    //kv-tab-pane[@kvtitle='vm.l.attribute_Order']//aside//span[contains(text(),'${ten_shop}')]

Click đồng bộ tất cả đơn hàng
    [Documentation]      DÙNG Được cho cả case đơn hàng và case hoá đơn
    Click Element    ${button_omni_dongbo_tat_ca}
    wait until page finish loading

Kiểm tra messages lỗi trên popup Sync đơn đặt hàng Tiki, Lazada, Shopee, Sendo
    [Documentation]    NOTE: chỉ dùng được với case tìm kiếm được kết quả hiển thị là 1 đơn đặt hàng
    [Arguments]    ${msg_error}
    ${text}    wait element and get text    ${label_messages_loi_hoa_don}
    should contain    ${text}    ${msg_error}

Kiểm tra thông tin trợ giá đơn hàng
    [Arguments]    ${input_tro_gia}
    ${input_tro_gia}    format vnd price     ${input_tro_gia}
    ${tro_gia}    wait element and get text    ${table_tro_gia_shopee}
    should be equal as strings     ${tro_gia}    ${input_tro_gia}
*** Variables ***
${table_tro_gia_shopee}                         //td[text()='Trợ giá Shopee:']/following-sibling::td[@class='txtB totalPrice ng-binding']
${url_giao_dich_dat_hang}                       ${web_url}/#/Orders
${textbox_tim_kiem_phieu_dat_hang}              //input[@placeholder='Theo mã phiếu đặt' and @ng-model='filterQuickSearch']
${table_ket_qua_tim_kiem}                       (//tbody[@role='rowgroup'])[2]    #//*[@id='tblsub']
${button_huy_phieu_dat_hang}                    //a[@ng-show='hasVoid']
${button_dong_y}                                //button[@ng-enter='onConfirm()']
${xpath_hoa_don_dat_hang}                       //form[@name='invoice']
${check_box_da_huy}                             //label[text()='Đã hủy']
#đồng bộ đơn đặt hàng trên sàn về KV
${button_kvopenSyncSalesChannel}                //a[@class='btn btn-success kvopenSyncSalesChannel']
${text_box_tim_kiem_theo_ma_dat_hang}           //input[@placeholder='Theo mã đặt hàng']
${xpath_results_search}                         //div[@ng-if="vm.itemType == 'order'"]
${button_close_oder_errors}                     //span[@class='k-window-title'][.='Đồng bộ Tiki, Lazada, Shopee, Sendo']/following-sibling::div//a[@role='button']|//span[@class='k-window-title'][.='Đồng bộ Tiktok Shop, Tiki, Lazada, Shopee, Sendo']/following-sibling::div//a[@role='button']
${button_dong_bo_lai}                           //a[@title='Đồng bộ lại']
#thông tin đơn hàng trên đơn đặt hàng
${xpath_thong_tin_don_hang}                     (//tbody[@role="rowgroup"]/tr)[4]
${label_ma_dat_hang}                            //div[preceding-sibling::label[text()='Mã đặt hàng:']]/strong
${label_ten_khach_hang}                         //div[preceding-sibling::label[text()='Khách hàng:']]/a
${label_trang_thai}                             (//div[preceding-sibling::label[text()='Trạng thái:']])[last()]
${label_nguoi_nhan}                             //div[preceding-sibling::label[text()='Người nhận:']]/span
${label_dien_thoai}                             //div[preceding-sibling::label[text()='Điện thoại:']]/span
${label_dia_chi}                                //div[preceding-sibling::label[text()='Địa chỉ:']]/span
${label_khu_vuc}                                //div[preceding-sibling::label[text()='Khu vực']]/span
${label_phuong_xa}                              //div[preceding-sibling::label[text()='Phường xã']]/span
${label_tong_so_luong}                          //td[@class='txtB totalPrice ng-binding' and preceding-sibling::td[contains(text(),'Tổng số lượng')]]
${label_tong_tien_hang}                         //td[@class='txtB totalPrice ng-binding' and preceding-sibling::td[contains(text(),'Tổng tiền hàng')]]
${label_giam_gia_phieu_dat}                     //td[@class='txtB totalPrice ng-binding' and preceding-sibling::td[contains(text(),'Giảm giá phiếu đặt')]]
${label_tong_cong}                              //td[@class='txtB totalPrice ng-binding' and preceding-sibling::td[contains(text(),'Tổng cộng')]]
${label_khach_da_tra}                           //td[@class='txtB totalPrice ng-binding' and preceding-sibling::td[contains(text(),'Khách đã trả')]]
${label_messages_loi_hoa_don}                   //label[@class='warning-title txtRed ng-binding']
${textbox_tim_theo_ten_ma_hang_hoa}             (//input[@placeholder='Theo mã, tên hàng hóa'])[1]
${button_omni_dongbo_tat_ca}                    //button[text()='Đồng bộ tất cả']
${label_ma_don_hang_loi}                        //strong[@class="txt-dark ng-binding"]