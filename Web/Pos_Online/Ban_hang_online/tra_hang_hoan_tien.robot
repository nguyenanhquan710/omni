*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        chua_xu_ly.robot
Resource        ban_hang_online.robot

*** Keywords ***

Đi đến trang 'Trả hàng hoàn tiền' Pos Online
    go to    ${url_tra_hang_hoan_tien}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

Kiểm tra đơn hàng ở trong DS 'Trả hàng hoàn tiền'
    [Arguments]    ${return_sn}
    FOR    ${i}     IN RANGE    3
        Đi đến trang 'Trả hàng hoàn tiền' Pos Online
        ${check}    run keyword and return status   Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    page should contain element    //span[contains(text(),'${return_sn}')]
        run keyword if    '${check}'=='True'    exit for loop
    END
    page should contain element    //span[contains(text(),'${return_sn}')]

Check tính năng hủy bỏ yêu cầu trả hàng hoàn tiền
    [Arguments]    ${return_sn}
    Wait Element And Click                          //span[contains(text(),'${return_sn}')]/ancestor::tr/following-sibling::tr[1]/td//a[text()='Xác nhận']
    Wait Until Element Is Visible                   ${button_huy_bo_yeu_cau}                             20s
    Wait Element And Click                          ${button_huy_bo_yeu_cau}
    page should contain element                     //span[contains(text(),'${return_sn}')]

Check tính năng xác nhận trong chi tiết đơn tab 'trả hàng hoàn tiền'
    [Arguments]    ${return_sn}
    Wait Element And Click                          //span[contains(text(),'${return_sn}')]/ancestor::tr/following-sibling::tr[1]/td//a[text()='Xác nhận']
    Wait Until Element Is Visible                   ${button_xac_nhan_yeu_cau}                             20s
    page should contain element                     ${button_huy_bo_yeu_cau}
    page should contain         Xác nhận yêu cầu trả hàng/hoàn tiền
    page should contain         Việc xác nhận yêu cầu của người mua có thể sẽ gây ảnh hưởng đến chỉ số Hiệu Quả Hoạt Động của shop. Bạn có chắc chắn muốn xác nhận?

Check điều kiện ẩn button xác nhận tab 'trả hàng hoàn tiền'
    Đi đến trang 'Trả hàng hoàn tiền' Pos Online
    page should not contain element                                             ${button_xac_nhan_tra_hang}

Check điều kiện hiển thị button xác nhận tab 'trả hàng hoàn tiền'
    Đi đến trang 'Trả hàng hoàn tiền' Pos Online
    page should contain element                                                 ${button_xac_nhan_tra_hang}

Check phân quyền user không có quyền xem tab 'trả hàng hoàn tiền'
    Wait Element And Click                                                  ${button_ban_hang_online}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage
    Wait Element And Click                                                  ${menu_don_hang}
    wait until page finish loading
    page should not contain element                                         ${tab_tra_hang_hoan_tien}

Check phân quyền user có quyền xem tab 'trả hàng hoàn tiền'
    Wait Element And Click          ${menu_don_hang}
    wait until page finish loading
    page should contain element     ${tab_tra_hang_hoan_tien}

*** Variables ***
${url_tra_hang_hoan_tien}                  ${URL}/posonline/#/order/return-refund
${tab_tra_hang_hoan_tien}                   //div[text()=' Trả hàng/Hoàn tiền ']
${button_xac_nhan_yeu_cau}                  //button[text()='Xác nhận ']
${button_huy_bo_yeu_cau}                    //button[text()=' Hủy bỏ ']
${button_ban_hang_online}                   //a[text()='Bán hàng Online']
${button_xac_nhan_tra_hang}                 //a[text()='Xác nhận']