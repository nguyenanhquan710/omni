*** Settings ***
Resource            ../../Api/Facebook/livesteam.robot
Resource            ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource            ../../Web/KiotViet/dang_nhap.robot
Resource            ../../Web/Pos_Online/Ban_hang_online/sale_online.robot
Library             DateTime
*** Variables ***
${lable_notfound_text}          //div[@class="livestream-connect-notfound-text"]

*** Keywords ***
Kiểm tra không có sự kiện phát trực tiếp
    [Arguments]    @{check_msg}
    wait until element is visible     ${lable_notfound_text}
    ${text}    get text    ${lable_notfound_text}
    should contains        ${text}     @{check_msg}