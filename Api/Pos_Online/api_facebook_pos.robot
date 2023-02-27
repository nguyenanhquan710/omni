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

*** Keywords ***
API post bài viết lên fanpage
    [Arguments]    ${ten_page}      ${access_token}     ${noi_dung}=random
    ${text}    generate random string      10
    ${noi_dung}    set variable if     '${noi_dung}'!='random'     ${noi_dung}    ${text}
    ${id_page}     Lấy pageId trong danh sách facebook page     ${ten_page}
    ${headers}    Create Dictionary     Content-type=application/json
    ${body}    catenate    {"access_token":"${access_token}","message":"${noi_dung}","scheduled_publish_time":null,"link":null}
    Create Session    lolo1    ${endpoint_messenger_fb}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /${id_page}/feed    headers=${headers}     data=${body}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}

Lấy pageId trong danh sách facebook page
    [Arguments]    ${ten_page}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}
    Create Session    lolo1    ${fb_pos_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    /webhook_management/list?retailerid=${fb_pos_retailer_id}    headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${id_page}    Get data from response json    ${resp.json()}     $[*][?(@.name=="${ten_page}")].id
    Log    ${id_page}
    [Return]     ${id_page}

Lấy tổng số hội thoại của facebook page
    [Arguments]    ${ten_page}
    ${id}   Lấy pageId trong danh sách facebook page    ${ten_page}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}
    Create Session    lolo1    ${fb_pos_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    /api/conversation/search/getTotalCount?pageid=${id}    headers=${headers}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${count}    catenate    ${resp.text}
    [Return]    ${count}

Lấy tổng số hội thoại gộp facebook page
    [Arguments]    ${ten_page_1}      ${ten_page_2}
    ${id_1}   Lấy pageId trong danh sách facebook page    ${ten_page_1}
    ${id_2}   Lấy pageId trong danh sách facebook page    ${ten_page_2}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}
    Create Session    lolo1    ${fb_pos_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    /api/conversation/search/getTotalCount?pageid=${id_1},${id_2}    headers=${headers}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${count}    catenate    ${resp.text}
    [Return]    ${count}

Kiểm tra chi tiết tin nhắn fbpos
    [Arguments]    ${ten_page}
    ${page_id}          Lấy pageId trong danh sách facebook page    ${ten_page}
    ${conversation_id}  Lấy id tin nhắn đầu tiên                    ${page_id}
    Lấy nội dung chat trong cuộc hội thoại                          ${page_id}  ${conversation_id}

Kiểm tra chi tiết bình luận fbpos
    [Arguments]    ${ten_page}
    ${page_id}          Lấy pageId trong danh sách facebook page    ${ten_page}
    ${conversation_id}  Lấy id bình luận đầu tiên                   ${page_id}
    Lấy nội dung chat trong bình luận                               ${page_id}  ${conversation_id}

Lấy id tin nhắn đầu tiên
    [Arguments]    ${page_id}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}
    Create Session    lolo1    ${fb_pos_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    /api/conversation/search?type=messenger&sortBy=time&pageid=${page_id}&limit=10  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${conversation_id}    Get data from response json    ${resp.json()}     $[0]._id
    Log    ${conversation_id}
    [Return]     ${conversation_id}

Lấy id bình luận đầu tiên
    [Arguments]    ${page_id}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}
    Create Session    lolo1    ${fb_pos_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    /api/conversation/search?sortBy=time&type=feed&pageid=${page_id}&limit=10  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${conversation_id}    Get data from response json    ${resp.json()}     $[0]._id
    Log    ${conversation_id}
    [Return]     ${conversation_id}


Lấy nội dung chat trong cuộc hội thoại
    [Arguments]    ${page_id}   ${conversation_id}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}
    Create Session    lolo1    ${fb_pos_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    /conversation/detail?pageid=${page_id}&conversationid=${conversation_id}&type=messenger&limit=10    headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}

Lấy nội dung chat trong bình luận
    [Arguments]    ${page_id}   ${conversation_id}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}
    Create Session    lolo1    ${fb_pos_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    /conversation/detail?pageid=${page_id}&conversationid=${conversation_id}&type=feed&limit=10    headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}

Thêm mới thông tin khách hàng trên facebook pos
    [Arguments]    ${ten_page}
    ${page_id}          Lấy pageId trong danh sách facebook page    ${ten_page}
    ${conversation_id}  Lấy id tin nhắn đầu tiên                    ${page_id}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json    retailer=${RETAILER_NAME}
    ${customer_name}        Generate Random String      5       [LETTERS]
    ${data}       set variable     {"Customer":{"Name":"${customer_name}","Gender":false,"CustomerSocials":[{"UidFacebook":"${conversation_id}","PsidFacebook":"${conversation_id}","PageIdFacebook":"${page_id}","RetailerId":${fb_pos_retailer_id},"BranchId":${BRANCH_ID}}]}}
    Log    ${data}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/customers   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    [Return]    ${resp.json()['Id']}

Tạo đơn đặt với thông tin khách hàng trên facebook pos
    [Arguments]    ${ten_page}      ${id_kh}    ${product_code}
    ${page_id}          Lấy pageId trong danh sách facebook page    ${ten_page}
    ${conversation_id}  Lấy id tin nhắn đầu tiên                    ${page_id}
    ${product_id}   Get product id thr API    ${product_code}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json
    ${data}     set variable    {"Order":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"OrderDetails":[{"BasePrice":340000,"IsRewardPoint":true,"Note":"","Price":340000,"ProductId":${product_id},"Quantity":1,"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":340000,"AccountId":0}],"Status":1,"Total":340000,"addToAccount":"0","PayingAmount":340000,"TotalBeforeDiscount":340000,"Customer":{"Id":${id_kh}},"FromFbPos":true}}
    Log    ${data}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/orders   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    [Return]    ${resp.json()['Code']}

Tạo hóa đơn với thông tin khách hàng trên facebook pos
    [Arguments]    ${ten_page}      ${id_kh}    ${product_code}
    ${page_id}          Lấy pageId trong danh sách facebook page    ${ten_page}
    ${conversation_id}  Lấy id tin nhắn đầu tiên                    ${page_id}
    ${product_id}   Get product id thr API    ${product_code}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${data}     set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien},"InvoiceDetails":[{"BasePrice":100000,"Price":100000,"ProductId":${product_id},"Quantity":1}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    [Return]    ${resp.json()['Code']}

Lấy danh sách giao lịch sử mua hàng facebook pos
    [Arguments]   ${id_kh}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}     retailer=${RETAILER_NAME}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    /api/customers/${id_kh}/transactionhistoryallbranch?CheckLimitedByTrans=true&$top=15&$skip=0&TransactionTypes=[%22Invoice%22,%22Order%22,%22Return%22]    headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}

Tạo hóa đơn từ thông tin đặt hàng trên facebook pos
    [Arguments]    ${ten_page}      ${id_kh}    ${product_code}     ${ma_dh}
    ${page_id}          Lấy pageId trong danh sách facebook page    ${ten_page}
    ${conversation_id}  Lấy id tin nhắn đầu tiên                    ${page_id}
    ${product_id}   Get product id thr API    ${product_code}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    ${id_nhanvien}  Get User ID by UserName     Admin
    ${data}     set variable    {"Invoice":{"BranchId":${BRANCH_ID},"RetailerId":${fb_pos_retailer_id},"CustomerId":${id_kh},"SoldById":${id_nhanvien}, "OrderCode": "${ma_dh}","InvoiceDetails":[{"BasePrice":100000,"Price":100000,"ProductId":${product_id},"Quantity":1}],"Payments":[{"Method":"Transfer","MethodStr":"Chuyểnkhoản","Amount":100000,"AccountId":0}],"Total":100000,"Type":1,"addToAccount":"0","PayingAmount":100000,"TotalBeforeDiscount":100000,"FromFbPos":true}}
    Log    ${data}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}    branchid=${BRANCH_ID}    Content-type=application/json   retailer=${RETAILER_NAME}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices   data=${data}  headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}       200
    [Return]    ${resp.json()['Code']}

Lấy sale channel id cho facebook pos
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}     retailer=${RETAILER_NAME}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    /api/salechannel?BranchId=${BRANCH_ID}    headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${sale_channel_id}    Get data from response json    ${resp.json()}     $[Data][?(@.Name=="Facebook")].Id
    [Return]    ${sale_channel_id}

Lấy danh sách đơn hàng trong quản lý đơn hàng
    ${sale_channel_id}  Lấy sale channel id cho facebook pos
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}     retailer=${RETAILER_NAME}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Get Request    lolo1    /api/Orders?$filter=(BranchId+eq+${BRANCH_ID}+and+SaleChannelId+eq+${sale_channel_id})&format=json&ListStatus=1,5,2,3    headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${count}    convert to number    ${resp.json()['Total']}
    should be true    ${count}>0
    [Return]    ${resp}

Lấy danh sách hóa đơn trong quản lý đơn hàng
    ${sale_channel_id}  Lấy sale channel id cho facebook pos
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}     retailer=${RETAILER_NAME}
    Create Session    lolo1    ${URL}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /api/invoices/list?$filter=(BranchId+eq+${BRANCH_ID}+and+SaleChannelId+eq+${sale_channel_id})&format=json&ListStatus=1,5,2,3    headers=${headers}
    Log    ${resp.text}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${count}    convert to number    ${resp.json()['Total']}
    should be true    ${count}>0
    [Return]    ${resp}

Lấy thông tin cấu hình thiết lập quản lý facebook
    [Arguments]    ${ten_page}
    ${page_id}          Lấy pageId trong danh sách facebook page    ${ten_page}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}     retailer=${RETAILER_NAME}
    Create Session    lolo1    ${fb_pos_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=    Get Request    lolo1    /page-setting/${retailer_id}/${page_id}    headers=${headers}
    Log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    set test variable    ${response}    ${response}
    [Return]    ${response}

Bật/Tắt tự động trả lời khi có bình luận mới trên bài viết
    [Documentation]    phải chạy keyword "Lấy thông tin cấu hình thiết lập quản lý facebook" trước khi chạy keyword này
    [Arguments]     ${ten_page}     ${auto_answer_comment}=true     #${content_answer_comment}=bình luận tự động
    ${page_id}          Lấy pageId trong danh sách facebook page    ${ten_page}
    ${response}    convert to string    ${response.text}
    ${response}     replace string    ${response}       "${page_id}"        "extra": { "pageName": "${ten_page}" }, "keySetting": "Setting", "settings"
    log    ${response}
    ${data}    convert string to json   ${response}
    ${auto_comment}       Get Data From Response Json         ${data}     $..AutoAnswerComment
    ${auto_comment}       convert to string         ${auto_comment}
    ${auto_comment}       convert to lower case     ${auto_comment}
    log    "AutoAnswerComment":${auto_comment}
    log    "AutoAnswerComment":${auto_answer_comment}
    ${body}     replace string    ${response}       "AutoAnswerComment":${auto_comment}      "AutoAnswerComment":${auto_answer_comment}
    log    ${body}
    ${headers}    Create Dictionary     Authorization=${fb_pos_bearertoken}     Content-type=application/json
    Create Session    lolo1    ${fb_pos_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=    Post Request    lolo1    /page-setting/${retailer_id}/${page_id}        headers=${headers}     data=${body}
    Log    ${response.text}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    set test variable    ${response}    ${response}
    [Return]    ${response}
