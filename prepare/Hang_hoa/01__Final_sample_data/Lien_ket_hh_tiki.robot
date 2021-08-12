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
                      KiotViet        ZY609          GHDCB001
                      KiotViet        N308          GHDDV001
                      KiotViet        CK-410          GHDI001
                      KiotViet        ZY606          GHDT011
                      KiotViet        KPOS-XL-2302          GHDU001
                      KiotViet        KPOS-XL-5500A          GHDI002
                      #KiotViet        1512314992784          GHDI003
                      KiotViet        KPOS-B06          TPG01
                      #KiotViet        8186838883830          TPG02
                      #KiotViet        4567221369577          TPG03
                      #KiotViet        3354787661808          HHCH02
                      #KiotViet        4086977163067          SIM002
