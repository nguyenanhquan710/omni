*** Settings ***
Resource           ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../Web/KiotViet/dang_nhap.robot
Resource           ../../Web/Pos_Online/Ban_hang_online/sale_online.robot
Resource           ../../Api/Facebook/livestream.robot
Resource           ../../Api/Pos_Online/api_facebook_pos.robot
Resource           livestream_kw.robot
Resource           livestream_android_appium_kw.robot

*** Variables ***
*** Test Cases ***
Kiểm tra cài đặt phát trực tiếp khi đã setting tại thiết lập chung
    [Tags]
*** Keywords ***