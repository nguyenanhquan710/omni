*** Settings ***
Resource        ../../Common/Lib/common_web_keywords.robot
Resource        ../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Nhập 'Tên đăng nhập'
    [Arguments]     ${user_name}
    wait element and input text      ${textbox_ten_dang_nhap}        ${user_name}

Nhập 'Mật khẩu'
    [Arguments]     ${password}
    input text      ${textbox_password}             ${password}

Đăng nhập quản lý
    click button    ${button_quan_ly}
    wait until page contains element    ${title_kiotviet}

Đăng nhập quản lý trên Kiotviet
    [Arguments]     ${URL}    ${user_name}    ${password}
    Open browser url      ${URL}   ${browser}
    Wait until page finish loading
    Nhập 'Tên đăng nhập'    ${user_name}
    Nhập 'Mật khẩu'         ${password}
    Đăng nhập quản lý
    Wait until page finish loading
    wait until element is visible    ${label_tong_quan}
    ${check}    ${none}    run keyword and ignore error    wait element and click     ${button_xem_ngay}
    run keyword if    '${check}'=='PASS'    Wait until page finish loading
    run keyword if    '${check}'=='PASS'    go to      ${URL}
    wait until page finish loading
    ${check}    ${none}    run keyword and ignore error    wait element and click    ${checkbox_quang_cao}
    run keyword if    '${check}'=='PASS'    Click element using JS    ${button_close_quang_cao}
    wait until element is not visible    ${button_close_quang_cao}



Click đăng xuất tài khoản
    Wait Element And Click      ${button_nguoi_dung}
    wait element and click      ${button_dang_xuat}
    wait until element is visible    ${textbox_ten_dang_nhap}

*** Variables ***
${textbox_ten_dang_nhap}             //*[@id='UserName']
${textbox_password}                  //*[@id='Password']
${button_quan_ly}                    //input[@type='submit' and @name='quan-ly']
${title_kiotviet}                    //img[@title='KiotViet']
${label_tong_quan}                   //a[text()='Tổng quan']
${button_xem_ngay}                   //button[text()='Xem ngay']
${button_nguoi_dung}                  //*[@id="mainHeader"]//a[@class="dpib userName"]
${button_dang_xuat}                  (//a[@ng-click="logout()"])[1]
${checkbox_quang_cao}                  //label[.=' Không hiển thị lần sau']
${button_close_quang_cao}            //span[@class='vodal-close']