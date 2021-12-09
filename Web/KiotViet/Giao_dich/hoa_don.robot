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
    [Arguments]    ${list_product}    ${list_imei}
    ${get_pr_id}      Get list product id thr API    ${list_product}
    FOR       ${item_pr_id}     ${item_list_imei}     IN ZIP      ${get_pr_id}    ${list_imei}
         ${xp_chon_imei}   StringFormat.Format String    ${button_omni_chon_imei}    ${item_pr_id}
         wait element and click    ${xp_chon_imei}
         Chọn nhiều imei cho sản phẩm    ${item_list_imei}
    END

Chọn nhiều imei cho sản phẩm
    [Arguments]    ${list_imei}
    Wait Until Page Contains Element    ${button_omni_tim_imei}     20s
    FOR      ${item_imei}    IN ZIP    ${list_imei}
         ${xp_imei}     StringFormat.Format String    ${button_omni_imei}    ${item_imei}
         Click Element    ${xp_imei}
    END
    wait element and click    ${button_omni_chon_imei_xong}

Click đồng bộ hoá đơn lỗi
    Click Element    ${button_omni_dongbo_tungdon}
    wait until page finish loading

*** Variables ***
${url_hoa_don}                ${URL}/#/Invoices
${xpath_hoa_don_cuoi_cung}                   //*[@id="grdInvoices"]/div[2]/table/tbody/tr[2]
${table_hoa_don}                             (//tbody[@role="rowgroup"])[2]
${table_responsive}                          //div[@class="table-responsive"][1]
#XPATH    trên popup Sync HOÁ ĐƠN Tiki, Lazada, Shopee, Sendo
${button_omni_dongbo}                        //i[@class='fas fa-sync-alt']
${textbox_omni_search_theo_mahd}             //input[@ng-model="vm.orderCode"][@placeholder="Theo mã hóa đơn"]
${label_omni_ma_hd}                         //strong[@class='txt-dark ng-binding']
${button_omni_chon_imei}    //a[contains(@ng-click,"vm.showpopup({0}")]      #0:id sp
${button_omni_imei}     //span[contains(text(),'{0}')]
${button_omni_dongbo_tungdon}   //a[@class='txtGreen fas fa-sync-alt pull-right']
${button_omni_imei}     //span[contains(text(),'{0}')]
${button_omni_chon_imei_xong}    //div[@kendo-window='serialtWindow']//i[@class='fa fa-check-square']
${button_omni_tim_imei}     //div[@class='k-widget k-window k-window-custom k-window-serial kv-window']//input[@id='idTxtSearch']