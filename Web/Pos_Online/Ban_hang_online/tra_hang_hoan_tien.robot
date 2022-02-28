*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        chua_xu_ly.robot
*** Keywords ***

Đi đến trang 'Trả hàng hoàn tiền' Pos Online
    go to    ${url_tra_hang_hoan_tien}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

*** Variables ***
${url_tra_hang_hoan_tien}                  ${URL}/posonline/#/order/return-refund
${tab_tra_hang_hoan_tien}                   //div[text()=' Trả hàng/Hoàn tiền ']
${button_xac_nhan_tra_hang}                 //span[contains(text(),'${return_sn}')]/ancestor::tr/following-sibling::tr[1]/td//a[text()='Xác nhận']
${button_xac_nhan_yeu_cau}                  //button[text()='Xác nhận ']
${button_huy_bo_yeu_cau}                    //button[text()=' Hủy bỏ ']