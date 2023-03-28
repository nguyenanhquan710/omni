*** Settings ***
Resource          ../Common/Lib/common_keywords.robot
Resource          api_access.robot
Library           StringFormat
Library           DateTime

*** Variables ***
*** Keywords ***
Kiểm tra nội dung lịch sử thao tác
    [Arguments]     @{message}
    ${resp}    Lấy nội dung Lịch sử thao tác trang 1 qua API
    should contains     ${resp.text}    @{message}

Lấy nội dung Lịch sử thao tác trang 1 qua API
    [Arguments]     ${action_ids}=no     #    ActionIds= là bộ lọc Thao tác ex: ActionIds=2 => tất cả các log Cập Nhật, ActionIds=1 Thêm mới, ActionIds=3 -> Xóa
    ${today}    get current date    result_format=%Y-%m-%d
    ${time}     get current date     result_format=%H
    ${yesterday}    subtract time from date     ${today}    1d    result_format=%Y-%m-%d
    ${lstt_path}    Set Variable  /logs?format=json&%24inlinecount=allpages&BranchIds=${BRANCH_ID}&ActionIds=&UserIds=&FunctionIds=&FromDate=${yesterday}T${time}%3A00%3A00.000Z&ToDate=${today}T${time}%3A00%3A00.000Z&%24top=90
<<<<<<< HEAD
=======
    ${lstt_path}     run keyword if     '${action_ids}'!='no'    replace string     ${lstt_path}     ActionIds=      ActionIds=${action_ids}
    ...    ELSE    set variable    ${lstt_path}
>>>>>>> feature/KOL-6000
    Log    ${lstt_path}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;charset=utf-8    Retailer=${RETAILER_NAME}
    Create Session    ss1    ${API_URL}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    get Request    ss1    ${lstt_path}      headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}

Lấy nội dung chi tiết Lịch sử thao tác theo id lịch sử
    [Arguments]    ${id_message}
    ${lstt_path}     set variable       /logs/${id_message}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;charset=utf-8    Retailer=${RETAILER_NAME}
    Create Session    ss1    ${API_URL}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    get Request    ss1    ${lstt_path}      headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}

Lấy nội dung chi tiết Lịch sử thao tác theo id lịch sử