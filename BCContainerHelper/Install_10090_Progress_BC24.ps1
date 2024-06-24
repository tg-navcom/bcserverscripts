#Install-Module BcContainerHelper -Force
Import-Module BcContainerHelper
Write-BcContainerHelperWelcomeText

$containerName = 'progress-bc24'
$basePort = 10090
$password = 'N@vC)m'
$securePassword = ConvertTo-SecureString -String $password -AsPlainText -Force
$credential = New-Object pscredential 'navcom', $securePassword
$dbCred = New-Object pscredential 'docker_progress', (ConvertTo-SecureString -String 'fsdgdvcx4f' -AsPlainText -Force)
$auth = 'UserPassword'
$artifactUrl = Get-BcArtifactUrl -type 'Sandbox' -country 'pl' -version '24.1.0.0' -select 'Closest'
$licenseFile = 'C:\License\NAV.COM Dev 23 2024-05-27.bclicense'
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
    -memoryLimit 4G `
    -includeAL `
    -updateHosts:$false `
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
    -databaseName 'k_rf_2017_3_BC23' `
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

Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\NAV.COM_VFS_1.3.1.0.app" -skipVerification -syncMode Add -sync -install
Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\NAV.COM_EMN_2.0.0.1.app" -skipVerification -syncMode Add -sync -install
Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\NAV.COM_Tools_1.0.0.0.app" -skipVerification -syncMode Add -sync -install
Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\Polish Localization_7.0.2.3.app" -skipVerification -syncMode Add -sync -install
Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\Electronic Banking Base App_5.0.0.2_runtime_24.1.18927.19982.app" -skipVerification -syncMode Add -sync -install
Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\Polish Language (Poland)_10.1.0.1_runtime_24.1.18927.19498.app" -skipVerification -syncMode Add -sync -install

Get-BcContainerEventLog -containerName $containerName
Get-BcContainerDebugInfo -containerName $containerName

Remove-BcContainer $containerName

Restart-BcContainer $containerName