*** Settings ***
Library        String
Resource        ../../../../Resources/Environment_Data/Env_Product/xteamauto01_app.robot
Resource      ../../../../Api/Mobile/Android_api/api_hang_hoa.robot
*** Test Cases ***
Tạo hàng hóa khi chọn nhập validate tên hàng hóa và nhóm hàng
    [Tags]    KOL-5517
    ${ten_hh}    generate random string      4    [NUMBERS]abcdef
    ${x}    Tạo hàng hóa trên app      auto create hh ${ten_hh}    auto_test
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${x}

