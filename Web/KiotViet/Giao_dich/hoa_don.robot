*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        ../../../Api/api_danhmuc_hanghoa.robot

*** Keywords ***
Đi đến trang 'hoá đơn'
    go to   ${url_hoa_don}
    wait until page finish loading

Mở popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    wait element and click     ${button_omni_dongbo}
    wait until page finish loading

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
        ${xpath_imie_dau_tien_trong_list}    replace string using regexp    ${label_imie_dau_tien_trong_list}    {}    [${so_luong_imei}]
        wait element and click    ${xpath_imie_dau_tien_trong_list}
        click element using js    ${button_chon_imei_xong}
        wait until element is not visible    ${button_chon_imei_xong}
    END

Click đồng bộ hoá đơn lỗi
    Click Element    ${button_omni_dongbo_tungdon}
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
    wait element and click    ${button_chon_lo}
    wait element and click    ${label_lo_dau_tien_trong_list}
    wait element and input text    ${textbox_so_luong_hang_lodate}     ${so_luong_hang}
    click element using js    ${button_chon_lo_xong}
    wait until element is not visible    ${button_chon_lo_xong}

*** Variables ***
${url_hoa_don}                ${URL}/#/Invoices
${textbox_tim_kiem_theo_ma_phieu_dat}        //input[@ng-model="filterQuickSearch" and @placeholder="Theo mã hóa đơn"]
#XPATH    trên popup Sync HOÁ ĐƠN Tiki, Lazada, Shopee, Sendo
${button_omni_dongbo}                        //i[@class='fas fa-sync-alt']
${textbox_omni_search_theo_mahd_loi}         //input[@ng-model="vm.orderCode"][@placeholder="Theo mã hóa đơn"]
${label_omni_ma_hd}                         //strong[@class='txt-dark ng-binding']
${button_omni_dongbo_tungdon}               //a[@title="Đồng bộ lại"]
${button_chon_imei}                         //a[@class="chooseImei ng-scope"][.="Chọn IMEI"]
${label_imie_dau_tien_trong_list}           (//label[@class="serialChk"]/span){}
${button_chon_imei_xong}                    (//button[@ng-click='close()'][.='Xong'])[last()]
${button_close_invoice_error}               //span[@class='k-window-title'][.='Đồng bộ Tiki, Lazada, Shopee, Sendo']/following-sibling::div//a[@role='button']
${button_chon_lo}                           //a[@class="chooseImei ng-scope"][.="Chọn lô"]
${label_lo_dau_tien_trong_list}             (//label[@class="serialChk form-label control-label"]/span)[1]
${button_chon_lo_xong}                      (//button[@ng-enter='close()'][.='Xong'])[last()-1]
${textbox_so_luong_hang_lodate}             //input[@ng-change="onChangeBatchItem(item.Id)" and contains(@class,'ng-not-empty')]