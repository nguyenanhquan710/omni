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
    ${giam_gia_web}    get text    ${xpath_giam_gia_phieu_dat}
    should be equal as strings    ${giam_gia_web}    ${giam_gia_r}
    #kiểm tra tiền hàng
    ${tong_tien}    get text     ${xpath_tong_so_tien}
    ${tong_don_gia}    evaluate     ${don_gia}-${giam_gia}
    ${tong_don_gia}    format price    ${tong_don_gia}
    should be equal as strings    ${tong_tien}    ${tong_don_gia}

*** Variables ***
${url_giao_dich_dat_hang}                       ${web_url}/#/Orders
${textbox_tim_kiem_phieu_dat_hang}              //input[@placeholder='Theo mã phiếu đặt' and @ng-model='filterQuickSearch']
${table_ket_qua_tim_kiem}                       (//tbody[@role='rowgroup'])[2]    #//*[@id='tblsub']
${button_huy_phieu_dat_hang}                    //a[@ng-show='hasVoid']
${button_dong_y}                                //button[@ng-enter='onConfirm()']
${xpath_hoa_don_dat_hang}                       //form[@name='invoice']
#đồng bộ đơn đặt hàng trên sàn về KV
${button_kvopenSyncSalesChannel}                //a[@class='btn btn-success kvopenSyncSalesChannel']
${text_box_tim_kiem_theo_ma_dat_hang}           //input[@placeholder='Theo mã đặt hàng']
${xpath_results_search}                         //div[@ng-if="vm.itemType == 'order'"]
${button_close_oder_errors}                     //span[@class='k-window-title'][.='Đồng bộ Tiki, Lazada, Shopee, Sendo']/following-sibling::div//a[@role='button']
${button_dong_bo_lai}                           //a[@title='Đồng bộ lại']
#thông tin đơn hàng trên đơn đặt hàng
${xpath_thong_tin_don_hang}                     (//tbody[@role="rowgroup"]/tr)[4]
${xpath_giam_gia_phieu_dat}                     //td[.="Giảm giá phiếu đặt :"]/following-sibling::td/following-sibling::td
${xpath_tong_so_tien}                           //td[.="Tổng cộng:"]/following-sibling::td/following-sibling::td
#thông tin khách hàng trên đơn đặt hàng
