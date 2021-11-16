*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Đi đến 'Thiết lập giá'
    go to    ${url_thiet_lap_gia}
    wait until page finish loading

Tìm kiếm hàng hóa
    [Arguments]    ${ten_hang_hoa}
    input text     ${input_tim_kiem_hh}       ${ten_hang_hoa}
    press keys     ${input_tim_kiem_hh}       ENTER
    wait until page finish loading

Chọn giá của hàng hóa
    click element   ${input_gia}

Lấy giá mới của hàng hóa
    ${gia_moi_hang_hoa}    get text    ${label_input_gia_popup}
    [Return]    ${gia_moi_hang_hoa}

*** Variables ***
${url_thiet_lap_gia}                ${url}/#/PriceBook
${input_tim_kiem_hh}                //input[@placeholder="Tìm kiếm tên hàng"]
${input_gia}                        //td[@class="cell-total cell-total--input"]/input
${label_input_gia_popup}            //label[@class="control-label ng-binding"]