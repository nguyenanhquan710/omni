*** Settings ***
Library           DateTime
Library           StringFormat
Library           String
Library           ../Common/Lib/authorize.py
Resource          api_access.robot
Resource          api_danhmuc_hanghoa.robot
Resource          ../Api/api_thietlap.robot

*** Variables ***

*** Keywords ***
Lấy thông tin tại màn hình đối soát theo tên người dùng
    [Arguments]    ${ten_dang_nhap}    ${password}
    ${bearertoken}   Get BearerToken with other user      ${ten_dang_nhap}      ${password}
    ${headers}    create dictionary      Authorization=${bearertoken}       branchid=${BRANCH_ID}    retailer=${RETAILER_NAME}     accept=application/json, text/plain, */*    Content-Length=0
    create session    ss1     ${API_URL}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp}    get request     ss1     /retailers/retailsession
    log    ${resp.text}
    Log    ${resp.request.body}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}

Tìm kiếm hóa đơn với trạng thái chênh lệch đã thanh toán
    [Arguments]    ${ma_hoa_don}
    ${path}    set variable     /invoices/omnichannelInvoices?Includes=DeliveryInfoes&%24inlinecount=allpages&SuccessDateFilterType=thisweek&DeliveryStatus=3&ListPrefixChannels=%5B%22HDSPE%22%2C%22HDLZD%22%2C%22HDTTS%22%5D&%24top=15&%24orderby=PurchaseDate+desc&%24filter=(substringof(%27${ma_hoa_don}%27%2CCode)+and+PurchaseDate+eq+%27month%27+and+(Status+eq+3+or+Status+eq+1))
    #get request
    ${headers}    create dictionary      Authorization=${bearertoken}        retailer=${RETAILER_NAME}     accept=application/json    Content-Length=0
    create session    ss1     ${API_URL}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp}    Post request     ss1     ${path}      #params=${params}
    log    ${resp.text}
    Log    ${resp.request.body}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    should contain     ${resp.text}     ${ma_hoa_don}
    [Return]    ${resp}

Tìm kiếm hóa đơn với trạng thái chênh lệch chưa thanh toán
    [Arguments]    ${ma_hoa_don}
    ${path}    set variable     /invoices/omnichannelInvoices?Includes=DeliveryInfoes&%24inlinecount=allpages&SuccessDateFilterType=thisweek&DeliveryStatus=3&CrossCheckDiff=%5B2%5D&ListPrefixChannels=%5B%22HDSPE%22%2C%22HDLZD%22%2C%22HDTTS%22%5D&%24top=15&%24orderby=PurchaseDate+desc&%24filter=(substringof(%27${ma_hoa_don}%27%2CCode)+and+PurchaseDate+eq+%27month%27+and+(Status+eq+3+or+Status+eq+1))
    #get request
    ${headers}    create dictionary      Authorization=${bearertoken}        retailer=${RETAILER_NAME}     accept=application/json    Content-Length=0
    create session    ss1     ${API_URL}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp}    Post request     ss1     ${path}      #params=${params}
    log    ${resp.text}
    Log    ${resp.request.body}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    should contain     ${resp.text}     ${ma_hoa_don}
    [Return]    ${resp}

Lấy thông tin đơn hàng tại màn hình đối soát
    [Documentation]     Là tìm đơn hàng tại màn hình quản lý đơn từ sàn
    [Arguments]    ${ma_hoa_don}
    ${path}    set variable     /invoices/omnichannelInvoices?Includes=DeliveryInfoes&%24inlinecount=allpages&SuccessDateFilterType=thisweek&DeliveryStatus=3&ListPrefixChannels=%5B%22HDSPE%22%2C%22HDLZD%22%2C%22HDTTS%22%5D&%24top=15&%24orderby=PurchaseDate+desc&%24filter=(substringof(%27${ma_hoa_don}%27%2CCode)+and+PurchaseDate+eq+%27month%27+and+(Status+eq+3+or+Status+eq+1))
        #get request
    ${headers}    create dictionary      Authorization=${bearertoken}        retailer=${RETAILER_NAME}     accept=application/json    Content-Length=0
    create session    ss1     ${API_URL}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp}    Post request     ss1     ${path}      #params=${params}
    log    ${resp.text}
    Log    ${resp.request.body}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    should contain     ${resp.text}     ${ma_hoa_don}
    [Return]    ${resp}

Tạo phiếu thu khi thanh toán với đối tác sàn
    [Arguments]    ${ma_hoa_don}
    #    lấy thông tin đơn
    ${resp}    Lấy thông tin hóa đơn    ${ma_hoa_don}
    ${delivery_info_id}    set variable     ${resp.json()['DeliveryPayments'][0]['DeliveryInfoId']}
    ${InvoiceId}    set variable     ${resp.json()['Id']}
    ${Debt}    set variable     ${resp.json()['Debt']}
    ${Debt}    convert to number    ${Debt}
    ${partner_delivery_id}    set variable     ${resp.json()['DeliveryPayments'][0]['PartnerDeliveryId']}
    ${CustomerId}    set variable     ${resp.json()['CustomerId']}
    ${path}    set variable     /clientdelivery/makePaymentDeliveryFeeAndCOD
    ${Uuid}    generate random string     12    [NUMBERS]
    ${data}    set variable    {"DeliveryPayments":[{"DeliveryInfoId":${delivery_info_id},"InvoiceId":${InvoiceId},"PartnerDeliveryId":${partner_delivery_id},"BranchId":${BRANCH_ID},"CustomerId":${CustomerId},"Fee":0,"CodPrice":${Debt},"Method":"Transfer","AccountId":0,"Description":null}],"IsCompleteInvoice":false,"Transdate":null,"CheckType":"1","IgnoreRunBg":true,"IsOmni":true}
    Log    ${data}
#        #post request
    ${headers}    create dictionary      Authorization=${bearertoken}        retailer=${RETAILER_NAME}     accept=application/json    content-type=application/json;charset=utf-8
    create session    ss1     ${API_URL}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp}    Post request     ss1     ${path}      data=${data}
    log    ${resp.text}
    Log    ${resp.request.body}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    should contain     ${resp.text}     Thanh toán thành công hóa đơn
    [Return]    ${resp}