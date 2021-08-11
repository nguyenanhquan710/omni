*** Settings ***
Suite Setup       Init Test Environment    ${env}    ${remote}    ${account}        ${headless_browser}
Resource          ../Sources/hanghoa.robot
Resource          ../../../config/env_product/envi.robot
Resource          ../../../core/API/api_access.robot
Resource          ../../../core/API/api_tiki.robot
Resource          ../../../core/API/api_danhmuc_hanghoa.robot

*** Test Cases ***    Shop tiki       SKU tiki            Mã sp
Lien ket              [Tags]               TIKI
                      [Template]           Mapping product with tiki thr API
                      KiotViet        2039509618001          GHDCB001
                      KiotViet        4086560822203          GHDDV001
                      KiotViet        7295943545791          GHDI001
                      KiotViet        8088994630405          GHDT011
                      KiotViet        4618454523813          GHDU001
                      KiotViet        2125788788402          GHDI002
                      KiotViet        1512314992784          GHDI003
                      KiotViet        6940475868948          TPG01
                      KiotViet        8186838883830          TPG02
                      KiotViet        4567221369577          TPG03
                      KiotViet        3354787661808          HHCH02
                      KiotViet        4086977163067          SIM002
