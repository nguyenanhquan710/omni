*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Common/Lib/common_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Library         ../../../Common/Lib/number.py

*** Keywords ***
Đi đến trang 'hoá đơn'
    go to   ${url_hoa_don}
    wait until page finish loading

Tìm kiếm hóa đơn theo mã hóa đơn
    [Arguments]    ${ma_hd}
    Wait Element And Input Text    ${input_tim_kiem_hoa_don}    ${ma_hd}
    press keys    ${input_tim_kiem_hoa_don}    ENTER
    wait until element is visible    ${label_ma_hoa_don}   10s
    wait until page finish loading
    ${text}     get text    ${label_ma_hoa_don}
    should be equal as strings    ${ma_hd}      ${text}

Mở popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    FOR    ${i}    IN RANGE    3
        ${check}    run keyword and return status    wait element and click    ${button_omni_dongbo}
        run keyword if    '${check}'=='False'    reload page
        wait until page finish loading
        exit for loop if    ${check}
        run keyword if    '${i}'=='2'    fail     Nút đồng bộ đơn lỗi không hiển thị trên giao diện trang hoá đơn
    END

Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Wait Element And Click     ${button_close_invoice_error}

Tìm hoá đơn lỗi theo mã hoá đơn
    [Arguments]   ${invoice_code}
    wait element and input text    ${textbox_omni_search_theo_mahd_loi}     ${invoice_code}
    press keys    ${textbox_omni_search_theo_mahd_loi}    ENTER
    wait until page finish loading
    Wait Until Element Contains    ${label_omni_ma_hd}    ${invoice_code}

Chọn imei trên popup Sync Tiki, Lazada, Shopee, Sendo
    [Documentation]    cho phép chọn số lượng imei
    [Arguments]    ${so_luong_imei}
    ${so_luong_imei}    convert to integer    ${so_luong_imei}
    ${length}    evaluate   ${so_luong_imei}+1
    FOR    ${i}    IN RANGE    1    ${length}
        wait element and click    ${button_chon_imei}
        ${xpath_imie_dau_tien_trong_list}    replace string using regexp    ${label_imie_dau_tien_trong_list}    {}    [${i}]
        wait element and click    ${xpath_imie_dau_tien_trong_list}
        click element using js    ${button_chon_imei_xong}
        wait until element is not visible    ${button_chon_imei_xong}
    END

Click đồng bộ hoá đơn lỗi
    [Documentation]      DÙNG Được cho cả case đơn hàng và case hoá đơn
    Click Element    ${button_omni_dongbo_tungdon}
    wait until page finish loading

Click đồng bộ tất cả hoá đơn
    [Documentation]      DÙNG Được cho cả case đơn hàng và case hoá đơn
    Click Element    ${button_omni_dongbo_tat_ca}
    wait until page finish loading

Tìm kiếm hoá đơn trên trang 'Hoá đơn'
    [Arguments]    ${invoce_code}
    wait element and input text    ${textbox_tim_kiem_theo_ma_phieu_dat}    ${invoce_code}
    press keys    ${textbox_tim_kiem_theo_ma_phieu_dat}    ENTER
    wait until page finish loading
    wait until element is visible      //strong[@class="ng-binding"][text()="${invoce_code}"]

Chọn lô trên popup Sync Tiki, Lazada, Shopee, Sendo
    [Documentation]    cho phép chọn số lượng hàng hóa ở lô đầu tiên
    [Arguments]      ${so_luong_hang}
    wait element and click    (${button_chon_lo})[1]
    wait element and click    ${label_lo_dau_tien_trong_list}
    wait element and input text    ${textbox_so_luong_hang_lodate}     ${so_luong_hang}
    click element using js    ${button_chon_lo_xong}
    wait until element is not visible    ${button_chon_lo_xong}

Filter hóa đơn có trạng thái đã hủy
    wait element and click    ${checkbox_filter_da_huy}

Filter hóa đơn có trạng thái không giao được
    wait element and click    ${checkbox_filter_khong_giao_duoc}

Kiểm tra giá trị mã đặt hàng trên hóa đơn
    [Arguments]    ${ma_dh}
    ${text}     wait element and get text    ${label_ma_dat_hang_hoa_don}
    should be equal as strings     ${text}      ${ma_dh}

Kiểm tra giá trị tên khách hàng trên hóa đơn
    [Arguments]    ${ten_kh}
    wait until element is enabled     ${label_ten_khach_hang_hoa_don}
    FOR    ${i}    IN RANGE      4
        ${value}    Execute JavaScript Get Text    ${label_ten_khach_hang_hoa_don}
        ${check}    run keyword and return status      should contain        ${value}    ${ten_kh}
        exit for loop if    ${check}
        sleep    1s
        run keyword if     '${i}'=='2'    Fail     Sai giá trị tên KH hiển thị trên HD
    END

Kiểm tra giá trị người nhận trên hóa đơn
    [Arguments]    ${nguoi_nhan}
    ${text}     get inner text              ${label_nguoi_nhan_hoa_don}
    should be equal as strings              ${text}      ${nguoi_nhan}

Kiểm tra giá trị điện thoại trên hóa đơn
    [Arguments]    ${dien_thoai}
    ${text}     get inner text    ${label_dien_thoai_hoa_don}
    should be equal as strings     ${text}      ${dien_thoai}

Kiểm tra giá trị địa chỉ trên hóa đơn
    [Arguments]    ${dia_chi}
    ${text}     get inner text    ${label_dia_chi_hoa_don}
    should be equal as strings     ${text}      ${dia_chi}

Kiểm tra giá trị khu vực trên hóa đơn
    [Arguments]    ${khu_vuc}
    ${text}     get inner text    ${label_khu_vuc_hoa_don}
    should be equal as strings     ${text}      ${khu_vuc}

Kiểm tra giá trị phường xã trên hóa đơn
    [Arguments]    ${phuong_xa}
    ${text}     get inner text    ${label_phuong_xa_hoa_don}
    should be equal as strings     ${text}      ${phuong_xa}

Kiểm tra trạng thái đơn hàng trên hóa đơn
    [Arguments]    ${trang_thai}
    ${text}    get inner text    ${label_trang_thai_hoa_don}
    should be equal as strings     ${text}      ${trang_thai}

Kiểm tra trạng thái giao trên hóa đơn
    [Arguments]    ${trang_thai}
    ${text}    get inner text    ${label_trang_thai_giao}
    should be equal as strings     ${text}      ${trang_thai}
    [Return]    ${text}

Kiểm tra tổng số lượng của đơn hàng trên hóa đơn
    [Arguments]    ${tong_so_luong}
    ${text}     wait element and get text    ${label_tong_so_luong_hoa_don}
    should be equal as strings     ${text}      ${tong_so_luong}

Kiểm tra tổng tiền hàng của đơn hàng trên hóa đơn
    [Arguments]    ${tong_tien_hang}
    ${tong_tien_hang}  format vnd price    ${tong_tien_hang}
    ${text}     wait element and get text    ${label_tong_tien_hang_hoa_don}
    should be equal as strings     ${text}      ${tong_tien_hang}

Kiểm tra giảm giá của đơn hàng trên hóa đơn
    [Arguments]    ${giam_gia}
    ${giam_gia}  format vnd price    ${giam_gia}
    ${text}     wait element and get text    ${label_giam_gia_phieu_dat_hoa_don}
    should be equal as strings     ${text}      ${giam_gia}

Kiểm tra tổng giá của đơn hàng trên hóa đơn
    [Arguments]    ${tong_gia}
    ${tong_gia}  format vnd price    ${tong_gia}
    ${text}     wait element and get text    ${label_khach_can_tra_hoa_don}
    should be equal as strings     ${text}      ${tong_gia}

Kiểm tra số tiền khách đã trả của đơn hàng trên hóa đơn
    [Arguments]    ${tien_kh}
    ${tien_kh}  format vnd price    ${tien_kh}
    ${text}     wait element and get text    ${label_khach_da_tra_hoa_don}
    should be equal as strings     ${text}      ${tien_kh}

Kiểm tra danh sách hàng hóa trong đơn hàng trên hóa đơn
    [Arguments]    ${list_ma_hang}  ${list_ten_hang}  ${list_so_luong}  ${list_don_gia}  ${list_giam_gia}  ${list_gia_ban}  ${list_thanh_tien}
    ${length}   get length    ${list_ma_hang}
    FOR    ${index}      IN RANGE    ${length}
        ${don_gia}       format vnd price    ${list_don_gia[${index}]}
        ${gia_ban}       format vnd price    ${list_gia_ban[${index}]}
        ${thanh_tien}    format vnd price    ${list_thanh_tien[${index}]}
        wait until page contains element    //td[preceding-sibling::td/a[text()='${list_ma_hang[${index}]}'] and text()='${list_ten_hang[${index}]}' and position()=(//th[@data-title='Tên hàng']/@data-index)+1]
        wait until page contains element    //td[preceding-sibling::td/a[text()='${list_ma_hang[${index}]}'] and text()='${list_so_luong[${index}]}' and position()=(//th[@data-title='Số lượng']/@data-index)+1]
        wait until page contains element    //td[preceding-sibling::td/a[text()='${list_ma_hang[${index}]}'] and text()='${don_gia}' and position()=(//th[@data-title='Đơn giá']/@data-index)+1]
#        wait until page contains element    //td[preceding-sibling::td/a[text()='${list_ma_hang[${index}]}'] and text()='${list_giam_gia[${index}]}' and position()=(//div[@id='tblsub']//th[@data-title='Giảm giá']/@data-index)+1]
        wait until page contains element    //td[preceding-sibling::td/a[text()='${list_ma_hang[${index}]}'] and text()='${gia_ban}' and position()=(//th[@data-title='Giá bán']/@data-index)+1]
        wait until page contains element    //td[preceding-sibling::td/a[text()='${list_ma_hang[${index}]}'] and text()='${thanh_tien}' and position()=(//th[@data-title='Thành tiền']/@data-index)+1]
    END

Kiểm tra lô hàng
    [Arguments]    ${lo_date_info}    #example    lo 3 - 08/01/2022
    ${text}     wait element and get text    ${label_lo_date_info}
    should be equal as strings     ${text}      ${lo_date_info}

Kiểm tra messages lỗi trên popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    [Documentation]    NOTE: chỉ dùng được với case tìm kiếm được kết quả hiển thị là 1 hoá đơn
    [Arguments]    ${msg_error}
    ${text}    wait element and get text    ${label_messages_loi_hoa_don}
    should contain    ${text}    ${msg_error}

Kiểm tra mã chuyển hoàn trên hoá đơn Shopee
    [Documentation]    dùng khi chuyển hoàn đơn "Không Tick chọn tự động xác nhận vận đơn đã chuyển hoàn" => hoá đơn sẽ có mã trả hàng trả về
    [Arguments]    ${ma_dh}    #mã đơn hàng ví dụ: KOL1640243588758
    ${text}    wait element and get text    ${label_ma_tra_hang}
    should be equal as strings    ${text}     CHHDSPE_${ma_dh}

Tìm hoá đơn lỗi theo tên hoặc mã hàng hoá
    [Arguments]    ${ten_ma_hang_hoa}
    wait element and input text      ${textbox_hd_tim_theo_ten_ma_hang_hoa}    ${ten_ma_hang_hoa}
    press keys    ${textbox_hd_tim_theo_ten_ma_hang_hoa}    ENTER
    wait until page finish loading

Kiểm tra thông tin trợ giá hoá đơn
    [Arguments]     ${input_tro_gia}
    ${input_tro_gia}    format vnd price     ${input_tro_gia}
    ${tro_gia}    wait element and get text    ${table_tro_gia_shopee_hd}
    should be equal as strings     ${tro_gia}    ${input_tro_gia}

Kiểm tra thông tin các loại phí trả đối tác giao hàng
    [Arguments]    @{check_list_msg}
    ${lenght}    get length    ${check_list_msg}
    @{check_list_msg_vnd}    create list
    FOR    ${i}    IN RANGE    ${lenght}
        ${price_list}    get regexp matches    ${check_list_msg}[${i}]    \\d+
        ${price}    format vnd price     ${price_list}[0]
        ${price_vnd}    replace string using regexp    ${check_list_msg}[${i}]    ${price_list}[0]    ${price}
        append to list    ${check_list_msg_vnd}    ${price_vnd}
    END
    log    ${check_list_msg_vnd}
    wait until element is visible    ${label_fee_dtgh}
    mouse over   ${label_fee_dtgh}
    ${text}    wait element and get text    ${inner_fee_dtgh_detai}
    log    ${text}
    should contains    ${text}      @{check_list_msg_vnd}

Kiểm tra tiền cần trả đối tác giao hàng
    [Arguments]     ${input_so_tien}
    ${input_so_tien}    format vnd price     ${input_so_tien}
    ${fee}    wait element and get text    ${label_tien_tra_dtgh}
    should be equal as strings    ${fee}    ${input_so_tien}

Tìm hoá đơn đầu tiên trên MH hoá đơn
    ${ma_hd}    wait element and get text     ${label_ma_hoa_don_dau_tien}
    Tìm kiếm hóa đơn theo mã hóa đơn      ${ma_hd}
    set test variable      ${ma_hd}    ${ma_hd}

Kiểm tra ghi chú trên hoá đơn
    [Arguments]     ${msg_check}
    FOR    ${i}    IN RANGE    3
        ${value}    execute javascript      return document.evaluate("${textarea_ghi_chu_hd}", document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue.innerText    ${textarea_ghi_chu_hd}
        ${check}    run keyword and return status     should contain      ${value}    ${msg_check}
        exit for loop if     ${check}
        run keyword if    '${check}'=='2'    fail      sai ghi chú
        Sleep    1s
    END
*** Variables ***
${url_hoa_don}                                  ${URL}/#/Invoices
${textbox_tim_kiem_theo_ma_phieu_dat}           //input[@ng-model="filterQuickSearch" and @placeholder="Theo mã hóa đơn"]
#XPATH    trên popup Sync HOÁ ĐƠN Tiki, Lazada, Shopee, Sendo
${button_omni_dongbo}                           //i[@class='fas fa-sync-alt']
${textbox_omni_search_theo_mahd_loi}            //input[@ng-model="vm.orderCode"][@placeholder="Theo mã hóa đơn"]
${label_omni_ma_hd}                             //strong[@class='txt-dark ng-binding']
${button_omni_dongbo_tungdon}                   //a[@title="Đồng bộ lại"]
${button_omni_dongbo_tat_ca}                    //button[text()='Đồng bộ tất cả']
${button_chon_imei}                             //a[@class="chooseImei ng-scope"][.="Chọn IMEI"]
${button_chon_imei_xong}                        (//button[@ng-click='close()'][.='Xong'])[last()]
${button_close_invoice_error}                   //span[@class='k-window-title'][.='Đồng bộ Tiktok Shop, Tiki, Lazada, Shopee, Sendo']/following-sibling::div//a[@role='button']
${input_tim_kiem_hoa_don}                       //input[@ng-model='filterQuickSearch']
${checkbox_filter_khong_giao_duoc}              //aside[preceding-sibling::h3[text()='Trạng thái']]//a[following-sibling::label[text()='Không giao được']]
${checkbox_filter_da_huy}                       //aside[preceding-sibling::h3[text()='Trạng thái']]//a[following-sibling::label[text()='Đã hủy']]
${label_ma_hoa_don}                             //div[preceding-sibling::label[text()='Mã hóa đơn:']]/strong
${label_ma_dat_hang_hoa_don}                    //div[preceding-sibling::label[text()='Mã đặt hàng:']]/strong
${label_ten_khach_hang_hoa_don}                 //div[preceding-sibling::label[text()='Khách hàng:']]/a
${label_trang_thai_hoa_don}                     (//div[preceding-sibling::label[text()='Trạng thái:']])[last()]
${label_trang_thai_giao}                        (//div[preceding-sibling::label[text()='Trạng thái giao:']]//select/option[@selected])[1]
${label_nguoi_nhan_hoa_don}                     //div[preceding-sibling::label[text()='Người nhận:']]/span
${label_dien_thoai_hoa_don}                     //div[preceding-sibling::label[text()='Điện thoại:']]/span
${label_dia_chi_hoa_don}                        //div[preceding-sibling::label[text()='Địa chỉ:']]/span
${label_khu_vuc_hoa_don}                        //div[preceding-sibling::label[text()='Khu vực']]/span
${label_phuong_xa_hoa_don}                      //div[preceding-sibling::label[text()='Phường xã']]/span
${label_tong_so_luong_hoa_don}                  //td[preceding-sibling::td[contains(text(),'Tổng số lượng')]]
${label_tong_tien_hang_hoa_don}                 //td[preceding-sibling::td[contains(text(),'Tổng tiền hàng')]]
${label_giam_gia_phieu_dat_hoa_don}             //td[preceding-sibling::td[contains(text(),'Giảm giá hóa đơn')]]
${label_imie_dau_tien_trong_list}               (//label[@class="serialChk"]/span){}
${button_chon_lo}                               //a[@class="chooseImei ng-scope"][.="Chọn lô"]
${label_lo_dau_tien_trong_list}                 (//label[@class="serialChk form-label control-label"]/span)[1]
${button_chon_lo_xong}                          (//span[text()='Chọn lô, hạn sử dụng']/following::div//button[text()='Xong'])[1]
${textbox_so_luong_hang_lodate}                 //input[@ng-change="onChangeBatchItem(item.Id)" and contains(@class,'ng-not-empty')]
${label_khach_can_tra_hoa_don}                  //td[preceding-sibling::td[contains(text(),'Khách cần trả')]]
${label_khach_da_tra_hoa_don}                   //td[preceding-sibling::td[contains(text(),'Khách đã trả')]]
${label_lo_date_info}                           //li[@class="tag-item ng-binding ng-scope"]
${label_messages_loi_hoa_don}                   //label[@class='warning-title txtRed ng-binding']
${textbox_hd_tim_theo_ten_ma_hang_hoa}          (//input[@placeholder='Theo mã, tên hàng hóa'])[last()]
${label_ma_tra_hang}                            //span[@ng-bind="dataItem.ReturnCode" and contains(text(),'CHHD')]
${table_tro_gia_shopee_hd}                      //td[text()='Trợ giá Shopee:']/following-sibling::td[@class='txtB ng-binding']
${inner_fee_dtgh_detai}                         //div[@class='tooltip-inner']              # dtgh = đối tác giao hàng
${label_fee_dtgh}                               (//div[@class='form-wrap channel-fee']/input[@data-placement='bottom'])[1]
${label_tien_tra_dtgh}                          (//label[text()='Còn cần trả ĐTGH:'])[2]/parent::div/div/span[@class='txtR ng-binding']
${label_ma_hoa_don_dau_tien}                    (//td[@class="cell-code"]/span[@class="ng-binding"])[4]
${textarea_ghi_chu_hd}                           //div[@ng-modal='dataItem.Description']