*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Resource          ../../../Resources/Environment_Data/Env_Product/xteamauto01_app.robot
Resource          api_dang_nhap.robot
*** Variables ***
${Endpoint_mobile}                            https://api-mobileprem.kiotonline.com
${endpoint_saleByTime}                        /fp/reports/saleByTime?EndDate=2022-06-22T23%3A59%3A59&StartDate=2022-06-01T00%3A00%3A00
*** Keywords ***
