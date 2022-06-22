*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    ../../../../Api/Mobile/iOS_api/api_dang_nhap.robot
Resource    ../../../../Api/Mobile/iOS_api/api_hang_hoa.robot


*** Variables ***
${Retailer}             xteamautotest
${UserName}             0902197710
${pass_word}            1

*** Test Cases ***
Tạo hàng hóa khi chọn nhập validate tên hàng hóa và nhóm hàng
    [Tags]      KOL-5517        smoke
    Tạo hàng hóa        ${Retailer}    ${UserName}    ${pass_word}

