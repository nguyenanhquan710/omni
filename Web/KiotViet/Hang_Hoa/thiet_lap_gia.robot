*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Đi đến 'Thiết lập giá'
    go to    ${url_thiet_lap_gia}
    wait until page finish loading

Tìm kiếm hàng hóa
    [Arguments]    ${ten_hang_hoa}
    input text     ${input_tim_kiem_hh}       ${ten_hang_hoa}
    press keys     ${input_tim_kiem_hh}       ENTER

Chọn giá của hàng hóa
    [Arguments]    ${ten_hang_hoa}
    wait element and click   //td[@class="cell-total cell-total--input" and preceding-sibling::td/span[normalize-space()='${ten_hang_hoa.strip()}']]/input

Lấy giá mới của hàng hóa
    ${gia_moi_hang_hoa}    get text    ${label_input_gia_popup}
    [Return]    ${gia_moi_hang_hoa}

*** Variables ***
${url_thiet_lap_gia}                ${web_url}/#/PriceBook
${input_tim_kiem_hh}                //input[@placeholder="Tìm kiếm tên hàng"]
${label_input_gia_popup}            //label[@class="control-label ng-binding"]