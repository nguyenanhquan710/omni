*** Settings ***
Resource        ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        ../../../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource        ../../../../../Api/Mobile/api_dang_nhap.robot
Resource        ../../../../../Api/api_access.robot
*** Variables ***
*** Keywords ***
Set bearer token cho testcase mobile
    ${bearertoken}    ${resp.cookies}    get bearertoken from api      admin
    set test variable    ${bearertoken}     ${bearertoken}