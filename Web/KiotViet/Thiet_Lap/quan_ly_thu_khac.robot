*** Settings ***
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Đi đến 'Quản lý thu khác'
    go to   ${url_quan_ly_thu_khac}
    wait until page finish loading

Click Cập nhật phiếu thu khác
    wait element and click     ${button_cap_nhat}
    wait until element is visible    ${button_save_cap_nhat}

Click bật tự động đưa vào hoá đơn
    ${check}    run keyword and return status    page should contain element     ${label_tu_dong_dua_vao_hd_active}
    run keyword if    '${check}'=='False'    click element    ${label_tu_dong_dua_vao_hd_not_active}

Click tắt tự động đưa vào hoá đơn
    ${check}    run keyword and return status    page should contain element     ${label_tu_dong_dua_vao_hd_not_active}
    run keyword if    '${check}'=='False'    click element    ${label_tu_dong_dua_vao_hd_active}

Click bật hoàn lại khi trả hàng
    ${check}    run keyword and return status    page should contain element     ${label_hoan_lai_khi_tra_hang_active}
    run keyword if    '${check}'=='False'    click element    ${label_hoan_lai_khi_tra_hang_not_active}

Click tắt hoàn lại khi trả hàng
    ${check}    run keyword and return status    page should contain element     ${label_hoan_lai_khi_tra_hang_not_active}
    run keyword if    '${check}'=='False'    click element    ${label_hoan_lai_khi_tra_hang_active}

Lưu cập nhật thu khác
    click element using js     ${button_cap_nhat}
*** Variables ***
${url_quan_ly_thu_khac}                                     ${web_url}/#/Surcharge
${button_cap_nhat}                                          //a[@ng-click='editSurcharge(dataItem)'][text()=' Cập nhật']
${button_save_cap_nhat}                                     //a[@ng-click='saveSurcharge()'][.='Lưu (F9)']
${label_tu_dong_dua_vao_hd_active}                          //label[.='Tự động đưa vào hóa đơn' and @class='checked']
${label_tu_dong_dua_vao_hd_not_active}                      //label[.='Tự động đưa vào hóa đơn' and @class='']
${label_hoan_lai_khi_tra_hang_active}                       //label[.='Hoàn lại khi trả hàng' and @class='checked']
${label_hoan_lai_khi_tra_hang_not_active}                   //label[.='Hoàn lại khi trả hàng' and @class='']