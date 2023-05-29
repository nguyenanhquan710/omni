*** Settings ***
Library           ../../Common/Lib/authorize.py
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
Resource          ../../Api/Pos_Online/api_facebook_pos.robot
*** Variables ***
*** Keywords ***
Tạo sự kiên phát trực tiếp
    [Documentation]    @{list_cu_phap} quy tắc đặt hàng nhập cú pháp chốt đơn bao gồm 1,2 hoặc cả 3 keyword sau : "từ khóa", "số lượng", "số điện thoại"
    ...    các toggle true/false trong Arguments khi dùng keyword này nếu thay đổi giá trị mặc định cần viết hẳn ra theo dạng auto_printing=true để không vào @{list_cu_phap}
    [Arguments]    ${ten_page_fb}    ${access_token_user_fb}    ${list_cu_phap}     ${ten_su_kien}=random        ${auto_printing}=true   ${auto_creating_order}=true   ${tu_dong_them_kh}=true   ${warning_out_of_quantity}=false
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

Kết nối livetream với sự kiện phát trực tiếp
    [Arguments]    ${ten_page_fb}       ${access_token_user_fb}    ${ma_su_kien}
    ${page_id}    Lấy page id theo tên page       ${access_token_user_fb}        ${ten_page_fb}
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    retailercode=${RETAILER_NAME}   retailerid=${retailer_id}
    ### pre body
    ${resp}     Lấy thông tin tất cả sự kiện phát trực tiếp
    ${event_inf}    get value from json    ${resp.json()}     $..data[?(@.id=='${ma_su_kien}')]
    ${price_book_name}     set variable    ${event_inf[0]['priceBookName']}
    ${created_time}     set variable    ${event_inf[0]['createdTime']}
    ${_id}     set variable    ${event_inf[0]['_id']}
    ${event_name}     set variable    ${event_inf[0]['name']}
    ${page_id}     set variable    ${event_inf[0]['pageId']}
    ${retailer_code}     set variable    ${event_inf[0]['retailerCode']}
    ${retailer_id}     set variable    ${event_inf[0]['retailerId']}
    ${fields}     set variable    ${event_inf[0]['LiveStreamFormula']['Fields']}
    ${fields}     convert json to string     ${fields}
    #### get video ID
    ${resp1}    Get link livestream facebook trên page    ${ten_page_fb}    ${access_token_user_fb}
    ${video_id_lst}    get value from json    ${resp1.json()}     $..data[?(@.live_status=='LIVE')].id
    ${video_id}    set variable    ${video_id_lst}[0]
    ###
    ${body}    set variable    {"LiveStreamFormula":{"Delimiter":{"Type":1,"Name":"Space","Value":" "},"UseFeature":true,"AutoPrinting":true,"AutoCreatingOrder":true,"WarningOutOfQuantity":false,"Fields":${fields}},"priceBookId":0,"priceBookName":"${price_book_name}","createdTime":${created_time},"status":2,"totalComments":0,"totalValidComments":0,"totalOrders":0,"revenue":0,"_id":"${_id}","branchId":${BRANCH_ID},"deleted":0,"id":"${ma_su_kien}","name":"${event_name}","pageId":"${page_id}","products":[],"retailerCode":"${retailer_code}","retailerId":${retailer_id},"livestreamId":"NOT_FOUND_${video_id}","videoId":"${video_id}"}

Get link livestream facebook trên page
    [Arguments]    ${ten_page_fb}    ${access_token_user_fb}
    ${time}    get current date    result_format=%Y-%m-%d
    ${page_id}    Lấy page id theo tên page       ${access_token_user_fb}        ${ten_page_fb}
    Create Session    lolo1    ${endpoint_messenger_fb}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=    Get Request    lolo1    /v15.0/${page_id}/videos?fields=id,description,title,live_status,permalink_url,created_time,thumbnails{uri}&access_token=${access_token_user_fb}&since=${time}
    Log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    set test variable    ${response}    ${response}
    [Return]    ${response}

Kết nối livetream với sự kiện phát trực tiếp
    [Arguments]    ${ten_page_fb}       ${access_token_user_fb}    ${ma_su_kien}
    ${page_id}    Lấy page id theo tên page       ${access_token_user_fb}        ${ten_page_fb}
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    retailercode=${RETAILER_NAME}   retailerid=${retailer_id}
    ### pre body
    ${resp}     Lấy thông tin tất cả sự kiện phát trực tiếp
    ${event_inf}    get value from json    ${resp.json()}     $..data[?(@.id=='${ma_su_kien}')]
    ${price_book_name}     set variable    ${event_inf[0]['priceBookName']}
    ${created_time}     set variable    ${event_inf[0]['createdTime']}
    ${_id}     set variable    ${event_inf[0]['_id']}
    ${event_name}     set variable    ${event_inf[0]['name']}
    ${page_id}     set variable    ${event_inf[0]['pageId']}
    ${retailer_code}     set variable    ${event_inf[0]['retailerCode']}
    ${retailer_id}     set variable    ${event_inf[0]['retailerId']}
    ${fields}     set variable    ${event_inf[0]['LiveStreamFormula']['Fields']}
    ${fields}     convert json to string     ${fields}
    #### get video ID
    ${resp1}    Get link livestream facebook trên page    ${ten_page_fb}    ${access_token_user_fb}
    ${video_id_lst}    get value from json    ${resp1.json()}     $..data[?(@.live_status=='LIVE')].id
    ${video_id}    set variable    ${video_id_lst}[0]
    ###
    ${body}    set variable    {"LiveStreamFormula":{"Delimiter":{"Type":1,"Name":"Space","Value":" "},"UseFeature":true,"AutoPrinting":true,"AutoCreatingOrder":true,"WarningOutOfQuantity":false,"Fields":${fields}},"priceBookId":0,"priceBookName":"${price_book_name}","createdTime":${created_time},"status":2,"totalComments":0,"totalValidComments":0,"totalOrders":0,"revenue":0,"_id":"${_id}","branchId":${BRANCH_ID},"deleted":0,"id":"${ma_su_kien}","name":"${event_name}","pageId":"${page_id}","products":[],"retailerCode":"${retailer_code}","retailerId":${retailer_id},"livestreamId":"NOT_FOUND_${video_id}","videoId":"${video_id}"}
    log    ${body}
    Create Session    API     ${fb_pos_api_endpoint}   headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    /livestream/script       data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Xóa sự kiện phát trực tiếp
    [Documentation]    truyền vào mã sự kiện
    [Arguments]     ${live_id}
    ${response}    Lấy thông tin tất cả sự kiện phát trực tiếp
    ${id}    Get data from response json    ${response.json()}    $.data[?(@.id=='${live_id}')]._id
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    retailercode=${RETAILER_NAME}   retailerid=${retailer_id}
    ${body}    set variable    {"_id":"${id}"}
    log    ${body}
    Create Session    API     ${fb_pos_api_endpoint}   headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Delete Request    API    /livestream/script       data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}

Lấy id fanpage đã kết nối
    ${resp}    Lấy danh sách fanpage facebook đã kết nối
    ${id_list}    get regexp matches     ${resp.text}     "id":"(\\d+)"      1
    [Return]    ${id_list}

Lấy thông tin tất cả sự kiện phát trực tiếp
    ${time}    get current date    result_format=%Y-%m-%d
    ${nextday}     add time to date      ${time}     1 days     result_format=%Y-%m-%d
    ${nextday}     convert date     ${nextday}      epoch      #result_format=epoch
    ${nextday}     convert to integer     ${nextday}
    ${day_ago}    subtract time from date    ${time}     30 days     result_format=%Y-%m-%d
    ${day_ago}     convert date     ${day_ago}      epoch
    ${day_ago}     convert to integer    ${day_ago}
    ${id_list}    Lấy id fanpage đã kết nối
    ${id_list}     convert list to string    ${id_list}
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    retailercode=${RETAILER_NAME}   retailerid=${retailer_id}
    ${body}    catenate    {"startTime":${day_ago}000,"endTime":${nextday}000,"pageIds":"${id_list}","skip":0,"limit":20,"status":0,"branchIds":${BRANCH_ID}}
    log    ${body}
    Create Session    API     ${fb_pos_api_endpoint}   headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    /livestream/script/list       data=${body}
    log    ${response.text}
    should not contain    ${response.text}     {"total":0,"data":[]}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]      ${response}
