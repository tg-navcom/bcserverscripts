Import-Module BcContainerHelper
Write-BcContainerHelperWelcomeText

$containerName = 'raiffeisen-bc24'
$basePort = 10100
$password = 'N@vC)m'
$securePassword = ConvertTo-SecureString -String $password -AsPlainText -Force
$credential = New-Object pscredential 'navcom', $securePassword
$dbCred = New-Object pscredential 'docker_raiffeisen', (ConvertTo-SecureString -String 'ds0ar43RFDs@A!dg' -AsPlainText -Force)
$auth = 'UserPassword'
$artifactUrl = Get-BcArtifactUrl -type 'Sandbox' -country 'pl' -version '24.4.22295.22925' -select 'Closest'
$licenseFile = 'C:\License\NAV.COM Dev 23 2024-08-19.bclicense'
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
    -updateHosts:$false `
    -databaseServer '192.168.2.2' `
    -databaseName 'k_rf_BC24' `
    -databaseCredential $dbCred `
    -enableTaskScheduler:$false `
    -WebClientPort $basePort `
	-ManagementServicesPort ($basePort+1) `
	-ClientServicesPort ($basePort+2) `
	-SoapServicesPort ($basePort+3) `
	-ODataServicesPort ($basePort+4) `
	-DeveloperServicesPort ($basePort+5) `
    -PublicDnsName "$($containerName).bc.nav.com.pl" `
    -PublishPorts @($basePort,($basePort+1),($basePort+2),($basePort+3),($basePort+4),($basePort+5)) `
    -myScripts @('C:\Install\AdditionalSetup.ps1')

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