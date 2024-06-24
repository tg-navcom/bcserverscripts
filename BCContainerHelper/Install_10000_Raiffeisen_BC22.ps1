Import-Module BcContainerHelper
Write-BcContainerHelperWelcomeText

$containerName = 'raiffeisen-bc22'
$password = 'N@vC)m'
$securePassword = ConvertTo-SecureString -String $password -AsPlainText -Force
$credential = New-Object pscredential 'navcom', $securePassword
$dbCred = New-Object pscredential 'docker_raiffeisen', (ConvertTo-SecureString -String 'ds0ar43RFDs@A!dg' -AsPlainText -Force)
$auth = 'UserPassword'
$artifactUrl = Get-BcArtifactUrl -type 'Sandbox' -country 'pl' -version '22.2.56969.57617' -select 'Closest'
$licenseFile = 'C:\License\6939216.bclicense'
New-BcContainer `
    -accept_eula `
    -containerName $containerName `
    -credential $credential `
    -auth $auth `
    -artifactUrl $artifactUrl `
    -imageName $containerName `
    -multitenant:$false `
    -assignPremiumPlan `
    -licenseFile $licenseFile `
    -isolation 'process' `
    -memoryLimit 3G `
    -includeAL `
    -updateHosts `
    -databaseServer '192.168.2.2' `
    -databaseName 'k_rf_2017_3_BC22' `
    -databaseCredential $dbCred `
    -enableTaskScheduler:$false `
    -WebClientPort 10000 `
	-ManagementServicesPort 10001 `
	-ClientServicesPort 10002 `
	-SoapServicesPort 10003 `
	-ODataServicesPort 10004 `
	-DeveloperServicesPort 10005 `
    -PublicDnsName "raiffeisen_bc22.bc.nav.com.pl" `
    -PublishPorts @(10000,10001,10002,10003,10004,10005)

New-BcContainerBcUser `
    -containerName $containerName `
    -Credential $credential `
    -ChangePasswordAtNextLogOn:$false `
    -PermissionSetId 'SUPER' `
    -assignPremiumPlan:$true `
    -databaseCredential $dbCred


Import-BcContainerLicense -containerName $containerName -licenseFile $licenseFile -restart

Add-FontsToBcContainer -containerName $containerName -path "C:\Install\Fonts\Amalia OT TTF\Amalia-Regular.ttf"

Remove-BcContainer $containerName