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
                      KiotViet        0099238232HH          GHDI003
                      KiotViet        KPOS-B06          TPG01
                      KiotViet        TIKIMAP3          TPG02
                      KiotViet        MATCAMBIEN          TPG03
                      KiotViet        sencayvuonginox-20          HHCH02
                      KiotViet        667567          SIM002
