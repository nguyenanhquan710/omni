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

Click thanh toán với đối tác sàn
    [Arguments]     