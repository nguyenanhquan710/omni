*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
*** Variables ***
*** Keywords ***
Get thông tin danh sách hội thoại facebook
    [Arguments]    ${page_id}
    ${headers}    Create Dictionary       Authorization=${bearertoken}
    Create Session    session1    ${fb_pos_api_endpoint}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1    /api/conversation/search?getPrintStatus=1&pageid=${page_id}&sortBy=time
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Api gộp page trong hội thoại
    [Documentation]    access_token của từng page
    [Arguments]    ${list_page_id}    ${list_access_token}
    ${headers}    Create Dictionary       Authorization=${bearertoken}
    ${body}    catenate    {"pageid":"${list_page_id}","access_token":"EAAGINEDhQzIBAMV4WqJTrjDT10TyjrPziDDWFdR6ZA7qzXtO70fYB45FSdphA31k8QWUTbQUhDqBHlUcXJf6mvWHoZBoafLep1w7hSBLY9gzJZBn2vFt1YQSLMcM72WXULQM37PkypxZBekgdPFepagUKzWGSPB07DbOzT85HA4pvCWnQY5s,EAAGINEDhQzIBAD3iQzN5hUWctMQiZCwxyB4TagZAJvqLZBkzWk3gNuGOG9UKWjFS32RZBQKzZCQSEKt384ZCETPb9jHwZBdZCsSvaE0w8XY8DDZApsFFCNxEXFJlokCf8CspAhDOdoRaiIz8ZAOJPhXCaAIk8DtcRu2Ktkhg4GeO7qdIGnYS4ZAsQr7,EAAGINEDhQzIBAIAnfzuGqZA84WfKHWobYgAzZB8e0JYzendG3ySTlkM21cBVU8nSoIaXTxFZAaOF2plnCsFx22Y1l9iZA6JfjmG4ZB5nSuCybZC1DlraHxLZCL7sWaVVu13UrQGBYQZCkTJ61tKzGkqZBroi6v7WD8C6OUaw1thhCyAEbZB8tVZBYTM,EAAGINEDhQzIBABjjtSZCTbD2X3FEgJ1oFMJT7marrAlqY4bSEUaZC7PHeb1ZAsnYHCgD5uOF2ekFZBFpd5fZCj6tSMZCcNMOXWhrrunVmpU2SzBAfpAtPODqwyQwU8DVuB8KYnP6a1w3ZCvxP4hIIAgW9ourOA1dDNGXgWEQcEhscHcl3NAnFWy,EAAGINEDhQzIBAGFvp8bI3i5ZBJUdFzXudpUrTvCFibL3MTCEnZB0VQXSB7hqljZBYCkpINrqEGOk1H4pAe0vD9ZAtMfFy0PN1ZCwv2DWh7RYlKiqMxSdWVQ8pSp87TbMV1k87QjDv4cEaJJd1GFC5RBr38qiucfhhiblZBZAWlGv2npZBOEVSvOY","retailerid":96669,"isRoleAdmin":"true,true,true,true,true","fbuser":{"Picture":"https:\/\/platform-lookaside.fbsbx.com\/platform\/profilepic\/?asid=136395931695473&height=50&width=50&ext=1676013956&hash=AeSAxSSSJb4xMXpVQ2Q","AppUserId":"136395931695473","Name":"Thiên Thiên"}}
    Create Session    session1    ${fb_pos_api_endpoint}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1    /api/conversation/search?getPrintStatus=1&pageid=${page_id}&sortBy=time
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Api gửi tin nhắn theo id khách hàng
    [Documentation]    SenderId là id khách hàng trong messenger
    [Arguments]     ${sender_id}        ${text}         ${access_token_page_fb}
    ${data}    set variable   {"message":{"text":"${text}","metadata":""},"messaging_type":"RESPONSE","recipient":{"id":"${sender_id}"}}
    log     ${data}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    session1    ${endpoint_messenger_fb}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Post request    session1    /v8.0/me/messages?access_token=${access_token_page_fb}    data=${data}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}