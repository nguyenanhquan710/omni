*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py
Resource          ../api_access.robot
Resource          api_pos.robot

*** Variables ***
*** Keywords ***
Lấy thông tin chi nhánh tại màn hình QL chi nhánh
    [Arguments]
