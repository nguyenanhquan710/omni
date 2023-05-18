*** Settings ***
Library           DateTime
Library           StringFormat
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Resource          ../api_access.robot
Resource          ../api_hanghoa.robot
Resource          ../api_nhanvien.robot
Resource          ../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
*** Variables ***
*** Keywords ***
Tạo sự kiên phát trực tiếp
    [Documentation]    @{list_cu_phap} quy tắc đặt hàng nhập cú pháp chốt đơn bao gồm 1,2 hoặc cả 3 keyword sau : "từ khóa", "số lượng", "số điện thoại"
    ...    các toggle true/false trong Arguments khi dùng keyword này nếu thay đổi giá trị mặc định cần viết hẳn ra theo dạng auto_printing=true để không vào @{list_cu_phap}
    [Arguments]    ${ten_page_fb}    ${access_token_user_fb}    @{list_cu_phap}     ${ten_su_kien}=random        ${auto_printing}=true   ${auto_creating_order}=true   ${tu_dong_them_kh}=true   ${warning_out_of_quantity}=false
    ${random}     generate random string     6     0123456789
    ${ten_su_kien}     set variable if        '${ten_su_kien}'=='random'     AUTO LIVE ${random}     ${ten_su_kien}
    ${length}    get length    ${list_cu_phap}
    ${fields}    create list
    FOR    ${i}    IN RANGE    ${length}
        IF   '${list_cu_phap}[${i}]'=='từ khóa'
             ${name}     set variable           ProductCode
             ${type}    evaluate    1
        ELSE IF     '${list_cu_phap}[${i}]'=='số lượng'
             ${name}     set variable           ProductQuantity
             ${type}    evaluate    2
        ELSE IF     '${list_cu_phap}[${i}]'=='số điện thoại'
             ${name}     set variable           PhoneNumber
             ${type}    evaluate    3
        END
        ${fields_1}      create dictionary     Type=${type}    Name=${name}   Order=${i}
        append to list    ${fields}    ${fields_1}
        log    ${fields}
    END
    ${fields}    convert to string    ${fields}
    ${fields}    Replace String       ${fields}    '    "
    log    ${fields}
    ${retailer_id}    get retailerid
    ${retailer_id}    convert to string    ${retailer_id}
    ${page_id}    Lấy page id theo tên page       ${access_token_user_fb}        ${ten_page_fb}
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    retailercode=${RETAILER_NAME}   retailerid=${retailer_id}
    ${body}     set variable    {"name":"${ten_su_kien}","pageId":"${page_id}","pageName":"${ten_page_fb}","retailerCode":"${RETAILER_NAME}","retailerId":${retailer_id},"branchId":${BRANCH_ID},"branchName":"chi nhánh trung tâm","status":1,"products":[],"LiveStreamFormula":{"UseFeature":${tu_dong_them_kh},"AutoPrinting":${auto_printing},"AutoCreatingOrder":${auto_creating_order},"WarningOutOfQuantity":${warning_out_of_quantity}, "Delimiter":{"Type":1,"Name":"Space","Value":" "},"Fields":${fields},"RetailerId":${retailer_id},"RetailerCode":"${RETAILER_NAME}","BranchId":${BRANCH_ID},"BranchName":"chi nhánh trung tâm","PriceBookId":0,"PriceBookName":"Bảng giá chung"}}
    log    ${body}
    Create Session    API     ${fb_pos_api_endpoint}   headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    /livestream/script       data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Get link livestream facebook trên page
    [Arguments]    ${ten_page_fb}    ${access_token_user_fb}
    ${page_id}    Lấy page id theo tên page       ${access_token_user_fb}        ${ten_page_fb}
    Create Session    lolo1    ${endpoint_messenger_fb}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=    Get Request    lolo1    /v15.0/${page_id}/videos?fields=id,description,title,live_status,permalink_url,created_time,thumbnails{uri}&access_token=${access_token_user_fb}&since=2023-05-18
    Log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    set test variable    ${response}    ${response}
    [Return]    ${response}

Kết nối
    [Arguments]    ${ten_page_fb}    ${access_token_user_fb}
    ${page_id}    Lấy page id theo tên page       ${access_token_user_fb}        ${ten_page_fb}
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    retailercode=${RETAILER_NAME}   retailerid=${retailer_id}
    ${body}    set variable    {"LiveStreamFormula":{"Delimiter":{"Type":1,"Name":"Space","Value":" "},"UseFeature":true,"AutoPrinting":true,"AutoCreatingOrder":true,"WarningOutOfQuantity":false,"Fields":[{"Type":1,"Name":"ProductCode","Order":0},{"Type":2,"Name":"ProductQuantity","Order":1},{"Type":3,"Name":"PhoneNumber","Order":2}]},"priceBookId":0,"priceBookName":"Bảng giá chung","createdTime":1684401271486,"status":2,"totalComments":0,"totalValidComments":0,"totalOrders":0,"revenue":0,"_id":"6465ec778e5f340011922bf6","branchId":1306000,"deleted":0,"id":"LIVE000003","name":"AUTO LIVE 791290","pageId":"101077151865360","products":[],"retailerCode":"xteamtestauto01","retailerId":1139555,"livestreamId":"NOT_FOUND_244240134860745","videoId":"244240134860745"}
    log    ${body}
    Create Session    API     ${fb_pos_api_endpoint}   headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    /livestream/script       data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}