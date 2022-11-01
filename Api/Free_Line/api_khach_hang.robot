*** Settings ***
Resource          ../api_access.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py

*** Variables ***
${endpoint_khachhang_raw}                   /customers/fp?format=json&Includes=TotalInvoiced&Includes=Location&Includes=WardName&ForManageScreen=true&ForSummaryRow=true&UsingTotalApi=true&UsingStoreProcedure=false&SwitchToOrmLite=true&$inlinecount=allpages&InvoicedLower=0&GroupId=0&DateFilterType=alltime&NewCustomerDateFilterType=alltime&NewCustomerLastTradingDateFilterType=alltime&CustomerBirthDateFilterType=alltime&FindString={0}&IsActive=true&InvoiceCode=&Comments=&BranchIds=[{1}]&EmailKeyword=&$top=10&$filter=((substringof('{0}',Code)+or+endswith(ContactNumber,'{0}')+or+substringof('{0}',ContactNumber)+or+substringof('{0}',SearchNumber)+or+substringof('{0}',Name)+or+substringof('{0}',TaxCode)+or+substringof('{0}',Organization))+and+BranchId+eq+{0}+and+IsActive+eq+true)
${endpoint_create_cust}                     /customers/fp
*** Keywords ***
Get customer id thr API by number phone free line
    [Arguments]    ${input_stt}    # số điện thoại
    [Timeout]    5 mins
    ${endpoint_khachhang}    StringFormat.Format String    ${endpoint_khachhang_raw}    ${input_stt}    ${BRANCH_ID}
    log     ${endpoint_khachhang}
    ${header}    Create Dictionary    Authorization=${bearertoken}    Retailer=${RETAILER_NAME}    Branchid=${BRANCH_ID}
    ${params}    Create Dictionary    format=json
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    RequestsLibrary.Get Request    lolo    ${endpoint_khachhang}    params=${params}    headers=${header}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    ${get_ID_kh}    Get Value From Json    ${resp1.json()}    $..Data[?(@.ContactNumber == '${input_stt}')].Id    #$.Data..Name
    ${cus_id}    set variable if      ${get_ID_kh}     ${get_ID_kh}[0]     0
    run keyword if     '${cus_id}'=='0'    fail     Khách hàng có sdt '${input_stt}' không tồn tại
    [Return]      ${cus_id}

Get thông tin KH qua API bằng sdt free line
    [Arguments]    ${input_stt}    # số điện thoại
    [Timeout]    5 mins
    ${endpoint_khachhang}    StringFormat.Format String    ${endpoint_khachhang_raw}    ${input_stt}    ${BRANCH_ID}
    log     ${endpoint_khachhang}
    ${header}    Create Dictionary    Authorization=${bearertoken}    Retailer=${RETAILER_NAME}    Branchid=${BRANCH_ID}
    ${params}    Create Dictionary    format=json
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    RequestsLibrary.Get Request    lolo    ${endpoint_khachhang}    params=${params}    headers=${header}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    ${get_ID_kh}    Get Value From Json    ${resp1.json()}    $..Data[?(@.ContactNumber == '${input_stt}')].Id    #$.Data..Name
    ${cus_id}    set variable if      ${get_ID_kh}     ${get_ID_kh}[0]     0
    run keyword if     '${cus_id}'=='0'    fail     Khách hàng có sdt '${input_stt}' không tồn tại
    ${get_cus_name}    Get Value From Json    ${resp1.json()}    $..Data[?(@.ContactNumber == '${input_stt}')].Name
    ${get_cus_Address}    Get Value From Json    ${resp1.json()}    $..Data[?(@.ContactNumber == '${input_stt}')].Address
    ${get_cus_WardName}    Get Value From Json    ${resp1.json()}    $..Data[?(@.ContactNumber == '${input_stt}')].WardName
    ${get_cus_LocationName}    Get Value From Json    ${resp1.json()}    $..Data[?(@.ContactNumber == '${input_stt}')].LocationName
    ${get_cus_Comments}    Get Value From Json    ${resp1.json()}    $..Data[?(@.ContactNumber == '${input_stt}')].Comments
    ${get_cus_CreatedDate}    Get Value From Json    ${resp1.json()}    $..Data[?(@.ContactNumber == '${input_stt}')].CreatedDate
    ${cus_inf}     create dictionary      id_KH=${cus_id}    ten_kh=${get_cus_name}[0]     sdt=${input_stt}[0]    ngay_tao=${get_cus_CreatedDate}[0]
                   ...     dia_chi=${get_cus_Address}[0]    khu_vuc=${get_cus_LocationName}[0]    phuong_xa=${get_cus_WardName}[0]    Comments=${get_cus_Comments}[0]
    LOG    ${cus_inf}
    [Return]      ${cus_inf}

Tạo KH mới qua API bằng số điện thoại free line
    [Documentation]      # THÊM địa chỉ tuỳ chỉnh, do phường xã và Khu vực đc set ID sẵn nên muốn thay đổi thì có thể get lại  LocationId và WardId
    [Arguments]       ${dia_chi}= 1A Yết Kiêu       ${khu_vuc}=Hà Nội - Quận Hoàn Kiếm    ${phuong_xa}=Phường Trần Hưng Đạo
    ${customer_name}        Generate Random String      5       [LETTERS]
    ${customer_name}     set variable    AUTO CRE API ${customer_name}
    FOR     ${i}    IN RANGE    4
        ${mobile_number}       Generate Random String      8       [NUMBERS]
        ${mobile_number}     set variable    08${mobile_number}
        ${check}    run keyword and return status    Get customer id thr API by number phone free line     ${mobile_number}
        continue for loop if    ${check}
        exit for loop
    END
    ${data_str}    set variable    {"Customer":{"BranchId":${BRANCH_ID},"IsActive":true,"Type":0,"temploc":"${khu_vuc}","tempw":"${phuong_xa}","Name":"${customer_name}","Organization":"","Address":"${dia_chi}","LocationName":"${khu_vuc}","LocationId":243,"WardId":30,"WardName":"${phuong_xa}","ContactNumber":"${mobile_number}","Facebook":"${mobile_number}","Comments":"Tài khoản KH tạo bằng API","CustomerGroupDetails":[],"RetailerId":667336,"Uuid":"c074d205-e6de-41ee-bf12-ee5b145c0f7d"},"isMergedSupplier":false,"isCreateNewSupplier":false,"MergedSupplierId":0,"SkipValidateEmail":false}
    log    ${data_str}
    ${headers1}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;charset=utf-8
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}   timeout=${timeout}     max_retries=${max_retries}
    ${resp3}=    Post Request    lolo    ${endpoint_create_cust}    data=${data_str}    headers=${headers1}
    Log    ${resp3.request.body}
    Log    ${resp3.json()}
    log    ${resp3.status_code}
    Should Be Equal As Strings    ${resp3.status_code}    200
    set test variable      ${mobile_number}    ${mobile_number}
    [Return]     ${customer_name}     ${mobile_number}


