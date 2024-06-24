Import-Module BcContainerHelper
Write-BcContainerHelperWelcomeText

$containerName = 'testbc22'
$password = 'P@ssw0rd'
$securePassword = ConvertTo-SecureString -String $password -AsPlainText -Force
$credential = New-Object pscredential 'admin', $securePassword
$auth = 'UserPassword'
$artifactUrl = Get-BcArtifactUrl -type 'Sandbox' -country 'pl' -select 'Latest'
$licenseFile = 'C:\License\4944962_BC22_2023-07-12.bclicense'
New-BcContainer `
    -accept_eula `
    -containerName $containerName `
    -credential $credential `
    -auth $auth `
    -artifactUrl $artifactUrl `
    -imageName 'testbc22' `
    -multitenant:$false `
    -assignPremiumPlan `
    -licenseFile $licenseFile `
    -isolation 'process' `
    -memoryLimit 4G `
    -includeAL `
    -updateHosts `
    -WebClientPort 8083 `
	-ManagementServicesPort 7345 `
	-ClientServicesPort 7346 `
	-SoapServicesPort 7347 `
	-ODataServicesPort 7348 `
	-DeveloperServicesPort 7349 `
    #-PublishPorts @(8083,7345,7346,7347,7348,7349) `
    -PublicDnsName "testbc22.nav.com.pl" `
    -additionalParameters @("--publish 8080:8080", `
                            "--publish 443:443", `
                            "--publish 7046-7049:7046-7049") `

Remove-BcContainer $containerName