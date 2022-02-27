*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        chua_xu_ly.robot
*** Keywords ***

Đi đến trang 'Đơn hủy' Pos Online
    go to    ${url_don_huy}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

*** Variables ***
${url_don_huy}                  ${URL}/posonline/#/order/cancellation
#${button_dong_y_huy}                //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//a[contains(text(),'Đồng ý')]
#${button_tu_choi_huy}               //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//a[contains(text(),'Từ chối')]
${button_popup_xac_nhan}              //button[text()='Xác nhận ']
${button_popup_huy}                    //button[text()=' Hủy bỏ ']