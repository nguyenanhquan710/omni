*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Resource          api_man_hinh_tong_quan.robot
Resource          ../api_danhmuc_hanghoa.robot
*** Variables ***
${endpoint_messenger}                 https://graph.facebook.com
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

Tạo khách hàng fb pos qua màn hình hội thoại
    [Documentation]    Chỉ dùng cho testcase tạo đơn hàng fb pos, vì thông tin địa chỉ khách hàng đc fix cứng
    [Arguments]     ${ten_kh}    ${sdt_kh}     ${uid_facebook}    ${page_id_fb}
    # prepare data
    ${ui_id}    generate random string     8     [LETTERS][NUMBERS]
    # Post request
    ${body}    set variable     {"Customer":{"Name":"${ten_kh}","Gender":false,"CustomerSocials":[{"UidFacebook":"${uid_facebook}","PsidFacebook":"${uid_facebook}","PageIdFacebook":"${page_id_fb}","Id":null,"RetailerId":${retailer_id},"BranchId":${BRANCH_ID},"CustomerId":null,"FanpageName":"${page_name}","FacebookName":"${ten_kh}","CompareCustomerId":null}],"Type":0,"IsActive":true,"BranchId":${BRANCH_ID},"ContactNumber":"${sdt_kh}","Address":"1 Yết Kiêu, Tỉnh Gia Lai","LocationId":213,"LocationName":"Gia Lai - Thành phố Pleiku","LastLocation":"Gia Lai - Thành phố Pleiku","WardName":"Phường Thống Nhất","LastWard":"Phường Thống Nhất","RetailerId":${retailer_id},"CustomerGroupDetails":[],"Uuid":"${ui_id}"}}
    ${headers}    Create Dictionary       Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}
    Create Session    session1    ${URL}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Post request    session1    /api/customers    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo phiếu mua hàng trên màn hình hội thoại facebook pos
    [Arguments]    ${ten_kh}    ${ma_hh_kv}    ${so_luong}    ${tien_thu_khac}    ${sale_channel_id}=3840
    # prepare data
    ${cus_id}    set variable     162079
    ${ui_id}    generate random string      12      [LETTERS][NUMBERS]
    ${user_id}    get user Id
    ${resp1}    Lấy thông tin hàng hóa KV    ${ma_hh_kv}
    ${id_hh}    set variable     ${resp1['Data'][0]['ProductId']}
    ${base_price}    set variable     ${resp1['Data'][0]['BasePrice']}
    ${base_price}    convert to integer     ${base_price}
    ${price}    evaluate      ${base_price}*${so_luong}
    ${amount}    evaluate     ${tien_thu_khac}+${price}
    # Post request
    ${body}    set variable     {"Invoice":{"addToAccount":"","BranchId":${BRANCH_ID},"CreatedBy":${user_id},"CreatedByGivenName":"${RETAILER_NAME}","CreatedDate":"","CustomerId":${cus_id},"Description":"","Discount":0.0,"FromFbPos":true,"Id":-1,"InvoiceDetails":[{"BasePrice":${base_price},"Discount":0.0,"IsLotSerialControl":false,"IsRewardPoint":false,"Note":"","Price":${base_price},"ProductCode":"${ma_hh_kv}","ProductId":${id_hh},"ProductName":"${ma_hh_kv}","Quantity":${so_luong}.0,"Unit":"","Uuid":"Android69-6c962${ui_id}b75f1"}],"InvoiceOrderSurcharges":[{"Price":${tien_thu_khac},"SurValue":${tien_thu_khac},"SurchargeId":1059,"SurchargeName":"Trợ giá Shopee"}],"OrderCode":"","PayingAmount":${amount},"Payments":[{"AccountId":-1,"Amount":${amount},"Id":-1,"Method":"Transfer"}],"RetailerId":${retailer_id},"SaleChannelId":${sale_channel_id},"SoldById":${user_id},"SubTotal":0.0,"Surcharge":${tien_thu_khac},"Total":${amount},"TotalBeforeDiscount":${base_price},"Type":1,"UsingCod":0,"Uuid":"AndroidFBPOS6-46c6-${ui_id}-16fc673d4140"}}
    ${headers}    Create Dictionary       Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}
    Create Session    session1    https://mobile-api-dev.kiotonline.shop    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Post request    session1    /invoices?v=1&widgetVersion=v3     data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Viết bình luận trên fanpage fb
    [Arguments]    ${post_id}     ${access_token_page_id}    ${message}
    ${body}    create dictionary    message=${message}
    ${headers}    Create Dictionary       Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}     Content-Length=149
    Create Session    session1    ${endpoint_messenger}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Post request    session1    /v7.0/${post_id}/comments?access_token=${access_token_page_id}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Like bình luận Facebook
    [Arguments]    ${conversation_id}    ${access_token}
    ${headers}    Create Dictionary       Authorization=${bearertoken}     retailer=${RETAILER_NAME}
    Create Session    session1    ${endpoint_messenger}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Post request    session1    /${conversation_id}/likes?access_token=${access_token}
    log    ${response.text}
    should contain      ${response.text}     "success":true
    Should Be Equal As Strings    ${response.status_code}    200

Lấy danh sách bình luận trên màn hình hội thoại
    [Arguments]    ${page_id}      ${app_user_id}
    ${path}    set variable     /api/conversation/search?pageid=${page_id}&skips=[{"pageId":"${page_id}","skip":0}]&pageRoles=[{"pageId":"${page_id}","isRoleAdmin":true}]&unassigned=0&appUserId=${app_user_id}&tags=[]&staff=[]&post_ids=[]&limit=150&type=feed&customer_tags=[]&phone=0&email=0&correctSyntax=0&sortBy=time
    log    ${path}
    ${headers}    Create Dictionary       Authorization=${bearertoken}     retailer=${RETAILER_NAME}
    Create Session    session1    ${fb_pos_api_endpoint}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1     ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xóa bình luận
    [Arguments]    ${id_comment}     ${access_token}
    ${path}    catenate     /${id_comment}?access_token=${access_token}
    log    ${path}
    ${headers}    Create Dictionary       Authorization=${bearertoken}     retailer=${RETAILER_NAME}
    Create Session    session1    ${endpoint_messenger}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Delete request    session1     ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Lấy chi tiết bình luận
    [Arguments]    ${page_id}      ${id_comment}    ${post_id}
    ${path}    set variable     /conversation/detail?pageid=${page_id}&conversationid=${id_comment}&postid=${post_id}&limit=150&include_parent_info=1&type=feed
    log    ${path}
    ${headers}    Create Dictionary       Authorization=${bearertoken}     retailer=${RETAILER_NAME}
    Create Session    session1    ${fb_pos_api_endpoint}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1     ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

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