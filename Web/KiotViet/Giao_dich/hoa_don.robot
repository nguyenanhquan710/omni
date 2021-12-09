*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        ../../../Api/api_danhmuc_hanghoa.robot
*** Keywords ***
Đi đến trang 'hoá đơn'
    go to   ${url_hoa_don}
    wait until page finish loading

Mở popup Sync Tiki, Lazada, Shopee, Sendo
    wait element and click     ${button_omni_dongbo}
    wait until page finish loading

Tìm hoá đơn lỗi theo mã hoá đơn
    [Arguments]   ${invoice_code}
    wait element and input text    ${textbox_omni_search_theo_mahd}     ${invoice_code}
    press keys    ${textbox_omni_search_theo_mahd}    ENTER
    wait until page finish loading
    Wait Until Element Contains    ${label_omni_ma_hd}    ${invoice_code}

Chọn imei trên popup Sync Tiki, Lazada, Shopee, Sendo
    [Documentation]    key này chỉ chọn 1 Imei
    wait element and click    ${button_chon_imei}
    wait element and click    ${xpath_imie_dau_tien_trong_list}
    click element using js    ${button_chon_imei_xong}
    wait until element is not visible    ${button_chon_imei_xong}


Click đồng bộ hoá đơn lỗi
    Click Element    ${button_omni_dongbo_tungdon}
    wait until page finish loading
    Wait Element And Click     ${button_close_invoice_error}

*** Variables ***
${url_hoa_don}                ${URL}/#/Invoices
${xpath_hoa_don_cuoi_cung}                   //*[@id="grdInvoices"]/div[2]/table/tbody/tr[2]
${table_hoa_don}                             (//tbody[@role="rowgroup"])[2]
${table_responsive}                          //div[@class="table-responsive"][1]
#XPATH    trên popup Sync HOÁ ĐƠN Tiki, Lazada, Shopee, Sendo
${button_omni_dongbo}                        //i[@class='fas fa-sync-alt']
${textbox_omni_search_theo_mahd}             //input[@ng-model="vm.orderCode"][@placeholder="Theo mã hóa đơn"]
${label_omni_ma_hd}                         //strong[@class='txt-dark ng-binding']
${button_omni_dongbo_tungdon}               //a[@title="Đồng bộ lại"]
${button_chon_imei}                         //a[@class="chooseImei ng-scope"][.="Chọn IMEI"]
${xpath_imie_dau_tien_trong_list}           (//label[@class="serialChk"]/span)[1]
${button_chon_imei_xong}                    (//button[@ng-click='close()'][.='Xong'])[last()]
${button_close_invoice_error}               //span[@class='k-window-title'][.='Đồng bộ Tiki, Lazada, Shopee, Sendo']/following-sibling::div//a[@role='button']