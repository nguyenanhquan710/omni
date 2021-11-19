*** Settings ***
Library    ./shopee.py
Library    JSONLibrary
Library    RequestsLibrary
Library    StringFormat

*** Test Cases ***
Shopee test
    ${timestamp}=    get timestamp
    ${host}     Catenate    https://partner.test-stable.shopeemobile.com
    ${path}     Catenate    /api/v1/item/get
    ${partner_id}   Catenate    100734
    ${partner_key}  Catenate    1e22f9756a2bc61b87ee3041be757e8c23bee112dae88be47dc00ad837530c55
    ${data}        StringFormat.Format String   {{"item_id":{0},"shopid":{1},"partner_id":{2},"timestamp":{3}}}   992850  2962    ${partner_id}  ${timestamp}
    ${sign}=    get signature    ${host}    ${path}    ${data}   ${partner_key}
    ${headers}=    Create Dictionary    Authorization=${sign}   Content-Type=application/json
    Create Session    API    ${host}   verify=True
    ${resp1}=    Post Request    API   ${path}   data=${data}    headers=${headers}
    log    ${resp1.status_code}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    Should Be Equal As Strings    ${resp1.status_code}    200
    log    test