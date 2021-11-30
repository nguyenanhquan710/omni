*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
*** Keywords ***
Đi đến trang 'đặt hàng'
    go to   ${url_giao_dich_dat_hang}
    wait until page finish loading

Tìm kiếm đơn hàng theo mã phiếu đặt
    [Arguments]    ${ma_phieu_dat_hang}
    Wait Element And Input Text    ${textbox_tim_kiem_phieu_dat_hang}    ${ma_phieu_dat_hang}
    press keys    ${textbox_tim_kiem_phieu_dat_hang}    ENTER
    wait until element is visible    //strong[@class='ng-binding'][text()='${ma_phieu_dat_hang}']    timeout=10s
    ${results}    wait element and get text    ${table_ket_qua_tim_kiem}
    log    ${results}
    [Return]    ${results}

Xoá đơn đặt hàng trên KV
    [Arguments]    ${ma_phieu_dat_hang}
    Đi đến trang 'đặt hàng'
    ${res}    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
    Wait Element And Click    ${button_huy_phieu_dat_hang}
    wait element and click    ${button_dong_y}
    wait until page finish loading

*** Variables ***
${url_giao_dich_dat_hang}    ${web_url}/#/Orders
${textbox_tim_kiem_phieu_dat_hang}    //input[@placeholder='Theo mã phiếu đặt' and @ng-model='filterQuickSearch']
${table_ket_qua_tim_kiem}    (//tbody[@role='rowgroup'])[2]    #//*[@id='tblsub']
${button_huy_phieu_dat_hang}    //a[@ng-show='hasVoid']
${button_dong_y}    //button[@ng-enter='onConfirm()']
${xpath_hoa_don_dat_hang}    //form[@name='invoice']
#đồng bộ đơn đặt hàng trên sàn về KV
${button_kvopenSyncSalesChannel}    //a[@class='btn btn-success kvopenSyncSalesChannel']
${text_box_tim_kiem_theo_ma_dat_hang}    //input[@placeholder='Theo mã đặt hàng']
${xpath_results_search}    //div[@ng-if="vm.itemType == 'order'"]
${button_close_oder_errors}     //span[@class='k-window-title'][.='Đồng bộ Tiki, Lazada, Shopee, Sendo']/following-sibling::div//a[@role='button']
${button_dong_bo_lai}    //a[@title='Đồng bộ lại']