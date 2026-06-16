// ********************************************************************************************
// File:    		officeeditor_api.js
// Description:		Office Editor Desktop Interfaces for Web Extensions (Chrome, Firefox, Edge), WebView2, etc.
//
// ********************************************************************************************

var OfficeEditorAPI$ = (function () {
  const _versionType = {
    Latest: 0,
    Exact: 1,
  };

  const OfficeEditorResultType = {
    Success: 0,
    Failure: 1,
    InvokeMethodFailure: 2,
    PluginNotFound: 4,
    PrintApplicationNotAvailable: 5,
    NoPrintersAvailable: 6,
    ClientMustUpgrade: 7,
    PluginNotFoundForUser: 8,
    PluginNotFoundForProxyUser: 9,
  };

  const Constants = {
    VersionType: _versionType,
    OfficeEditorResult: OfficeEditorResultType,
  };

  function _LogStart(funcName, logValues) {
    if (GetLoggingEnable()) {
      console.log(funcName + " enter");
      for (index in logValues) {
        for (key in logValues[index])
          console.log(funcName + ": " + key + " - " + JSON.stringify(logValues[index][key]));
      }
    }
  }

  function _LogExit(funcName, retName, retVal) {
    if (GetLoggingEnable()) {
      console.log(funcName + " exit");
      console.log(funcName + ": " + retName + " - " + JSON.stringify(retVal));
    }
  }

  // If v1 > v2 return 1. If v2 > v1 return -1. If v1==v2 return 0.
  function versionCompare(v1, v2) {
    if (v1.Major > v2.Major) return 1;
    else if (v1.Major < v2.Major) return -1;
    if (v1.Minor > v2.Minor) return 1;
    else if (v1.Minor < v2.Minor) return -1;
    if (v1.Update > v2.Update) return 1;
    else if (v1.Update < v2.Update) return -1;

    return 0;
  }

  async function CheckClientVersionOkAsync(serverInfo, locale) {
    let funcName = "CheckClientVersionOkAsync";
    _LogStart(funcName, [{ serverInfo: serverInfo }, { locale: locale }]);
    if (serverInfo.forceLatestClient) {
      try {
        const appVersion = await DesktopSupportAPI$.GetApplicationVersionAsync(
          "OfficeEditor",
          locale
        );
        const reqParts = serverInfo.minimumRequiredClientVersion.split(".");
        const serverReqVer = {
          Major: reqParts[0],
          Minor: reqParts[1],
          Update: reqParts[2],
        };
        const ret = versionCompare(serverReqVer, appVersion); // 1 if serverReqVer > appVersion
        if (ret > 0) {
          response = {
            officeEditorResult: OfficeEditorResultType.ClientMustUpgrade,
            invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
          };
          return response;
        }
      } catch (invokeMethodError) {
        response = {
          officeEditorResult: OfficeEditorResultType.InvokeMethodFailure,
          invokeMethodResult: invokeMethodError.InvokeMethodResult
            ? invokeMethodError.InvokeMethodResult
            : DesktopSupportAPI$.Constants.InvokeMethodResult.Error,
        };
        return response;
      }
    }

    response = {
      officeEditorResult: OfficeEditorResultType.Success,
      invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
    };

    _LogExit(funcName, "response", response);

    return response;
  }

  // ********************************************************************************************
  // Name:                lookupPluginAsycn
  // Description:         Called from a web page to retrieve the Enterprise Connect or
  //                      Office Editor plugin id from the client. Will create one if it does
  //                      already exist
  // Parameters:
  // - serverInfo:        Server specific info:
  //   - serverSignature:   The NGD serverSignature
  //   - Url:               The base url for the Content Server
  //   - userID:              The primary user running as
  //   - targetUserID:   	  	(optional) The user to proxy running as
  //
  // - locale:            The Content Server users locale
  //
  // Returns:
  // - officeEditorResult:    The Office Editor status. If unable to call invoke method,
  //                              officeEditorResult is always OfficeEditorResultType.InvokeMethodFailure
  // - invokeMethodResult:    The Invoke Method status. If able to call invoke method,
  //                              invokeMethodResult is always DesktopSupportAPI$.Constants.InvokeMethodResult.Success
  // - pluginId:              The Enterprise Connect or OfficeEditor plugin id that is configured on
  //                              the client for the current server
  // - primaryecpluginid:     The Enterprise Connect or OfficeEditor plugin id that is configured on
  //                              the client for the current server for the primary user when proxy user plugin doesn't exists
  //
  // ********************************************************************************************
  async function lookupPlugin(serverInfo, locale) {
    //  The required JSON
    // "Param":
    // 	{
    // 		"serversignature": "EC server signature",
    // 		"url": "The url of the server"
    // 		"userid": "Primary user id"
    // 		"proxyuserid": "Proxy user id"
    // 	}
    let funcName = "lookupPlugin";
    _LogStart(funcName, [{ serverInfo: serverInfo }, { locale: locale }]);

    const params = {
      serversignature: serverInfo.serverSignature,
      url: serverInfo.Url,
      userid: serverInfo.userID,
    };
    if (serverInfo.targetUserID) {
      params.proxyuserid = serverInfo.targetUserID;
    }

    let response = undefined;
    try {
      const applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
        "OfficeEditor",
        "LookupPlugin",
        params,
        locale
      );
      const OEResult = JSON.parse(applicationResult);
      response = {
        officeEditorResult: OEResult.apiStatus,
        invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
        pluginId: OEResult.pluginId,
        primaryecpluginid: OEResult.primaryecpluginid,
      };
    } catch (invokeMethodError) {
      response = {
        officeEditorResult: OfficeEditorResultType.InvokeMethodFailure,
        invokeMethodResult: invokeMethodError.InvokeMethodResult,
      };
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  // ********************************************************************************************
  // Name:                registerOEPlugin
  // Description:         Called internally to create an Office Editor plugin id on the client.
  //                      if it does not already exist
  // Parameters:
  // - serverInfo:        Server specific info:
  //   - Url:               The base url for the Content Server
  //   - DisplayName:   	  The Content Server Display Name (webedit.adminoe)
  //   - documentCaching:   The Document Caching setting (webedit.adminoe)
  //
  // - locale:            The Content Server users locale
  //
  // Returns:
  // - officeEditorResult:    The Office Editor status. If unable to call invoke method,
  //                              officeEditorResult is always OfficeEditorResultType.InvokeMethodFailure
  // - invokeMethodResult:    The Invoke Method status. If able to call invoke method,
  //                              invokeMethodResult is always DesktopSupportAPI$.Constants.InvokeMethodResult.Success
  // - pluginId:              The id of the OfficeEditor plugin that was created on the client
  // ********************************************************************************************
  async function registerOEPlugin(serverInfo, locale) {
    let funcName = "registerOEPlugin";
    _LogStart(funcName, [{ serverInfo: serverInfo }, { locale: locale }]);

    let response = undefined;
    try {
      const params = {
        Url: serverInfo.Url,
        DisplayName: serverInfo.displayName,
        UniqueDisplayName: serverInfo.displayName,
        EnableDocumentCaching: serverInfo.documentCaching,
      };

      const applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
        "OfficeEditor",
        "RegisterOEPlugin",
        params,
        locale
      );
      const invokeMethodResponse = JSON.parse(applicationResult);
      response = {
        officeEditorResult: invokeMethodResponse.apiStatus,
        invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
        pluginId: invokeMethodResponse.pluginId,
      };
    } catch (invokeMethodError) {
      response = {
        officeEditorResult: OfficeEditorResultType.InvokeMethodFailure,
        invokeMethodResult: invokeMethodError.InvokeMethodResult,
      };
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  async function launchEditOpenLegacy(
    serverInfo,
    documentId,
    targetVersionType,
    targetVersionId,
    openReadyOnly,
    documentOptions,
    locale
  ) {
    // The required JSON
    // "Param":
    // {
    //  "repository": "The plugin id the server",
    // 	"docid": "The id of the document to open",
    // 	"targetVersionType: "One of the OfficeEditorVersionType define at the top of this file",
    // 	"versionid": "An opaque string",
    // 	"readonly": "boolean - true to open readonly"
    // rest of parameters that were defined in oedata of edit_xxx.html in the past.
    // }

    let funcName = "launchEditOpenLegacy";
    _LogStart(funcName, [
      { serverInfo: serverInfo },
      { documentId: documentId },
      { targetVersionType: targetVersionType },
      { targetVersionId: targetVersionId },
      { openReadyOnly: openReadyOnly },
      { documentOptions: documentOptions },
      { locale: locale },
    ]);

    let params = {
      checkForVersionUpgrade: String(false), //Feature no longer supported so set to always be false.
      serversignature: serverInfo.serverSignature,
      repository: serverInfo.repository,
      docid: documentId,
      readonly: String(openReadyOnly),
      versionid: targetVersionId,
      vernum: targetVersionId,
      requiredVersion: serverInfo.minimumRequiredClientVersion,
      classPath: "OpenText.SyncAgent.Repository.ContentServerRepository",
      registry_values: {
        AllowZeroByteUpload: "true",
        AuthCheckURL: serverInfo.Url + "?func=fastedit.checklogin",
        Class: "OpenText.SyncAgent.Repository.ContentServerRepository",
        DisplayName: serverInfo.displayName,
        EnableDocumentCaching: serverInfo.documentCaching,
        UniqueDisplayName: serverInfo.displayName,
        Url: serverInfo.Url,
      },
    };

    let response = undefined;

    // set optional params if specified

    if (targetVersionId != undefined && targetVersionId != null) {
      params.versionid = targetVersionId;
    }

    if (documentOptions != undefined && documentOptions != null) {
      params.options = documentOptions;
    }

    try {
      let applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
        "OfficeEditor",
        "LaunchEditOpenLegacy",
        params,
        locale
      );
      const invokeMethodResponse = JSON.parse(applicationResult);
      response = {
        officeEditorResult:
          invokeMethodResponse.Status !== undefined
            ? invokeMethodResponse.Status
            : OfficeEditorResultType.Failure,
        invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
      };
    } catch (invokeMethodError) {
      response = {
        officeEditorResult: OfficeEditorResultType.InvokeMethodFailure,
        invokeMethodResult: invokeMethodError.InvokeMethodResult,
      };
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  // ********************************************************************************************
  // Name:                launchEditOpen
  //
  // Description:         Called internally to launch Edit/Open on a document.
  // - serverInfo:        Server specific info:
  //   - serverSignature:   The NGD serverSignature
  //   - Url:               The base url for the Content Server
  //   - userID:            The primary user running as
  //   - other parameters are optional
  //
  // Returns:
  // - officeEditorResult:    The Office Editor status. If unable to call invoke method,
  //                              officeEditorResult is always OfficeEditorResultType.InvokeMethodFailure
  // - invokeMethodResult:    The Invoke Method status. If able to call invoke method,
  //                              invokeMethodResult is always DesktopSupportAPI$.Constants.InvokeMethodResult.Success
  // ********************************************************************************************
  async function launchEditOpen(
    serverInfo,
    documentId,
    targetVersionType,
    targetVersionId,
    openReadyOnly,
    documentOptions,
    locale
  ) {
	
	// override start
		if (targetVersionId != undefined && targetVersionId != 'undefined') {
			
			window.location.href = `/otcs/cs.exe?func=Edit.Edit&nodeid=${documentId}&ReadOnly=${openReadyOnly}&VerNum=${targetVersionId}&uiType=1`;
			return;
		}
	// override end
	
    // The required JSON
    // "Param":
    // {
    //  "repository": "The plugin id the server",
    // 	"docid": "The id of the document to open",
    // 	"targetVersionType: "One of the OfficeEditorVersionType define at the top of this file",
    // 	"versionid": "An opaque string",
    // 	"readonly": "boolean - true to open readonly"
    // 	"userid": "Primary user id"
    // 	"proxyuserid": "Proxy user id"
    // }
    let funcName = "launchEditOpen";
    _LogStart(funcName, [
      { serverInfo: serverInfo },
      { documentId: documentId },
      { targetVersionType: targetVersionType },
      { targetVersionId: targetVersionId },
      { openReadyOnly: openReadyOnly },
      { documentOptions: documentOptions },
      { locale: locale },
    ]);

    let params = {
      repository: serverInfo.repository,
      docid: documentId,
      versiontype: targetVersionType,
      readonly: openReadyOnly,
      userid: serverInfo.userID,
    };
    if (serverInfo.targetUserID) {
      params.proxyuserid = serverInfo.targetUserID;
    }

    let response = undefined;

    // set optional params if specified

    if (targetVersionId != undefined && targetVersionId != null) {
      params.versionid = targetVersionId;
    }

    if (documentOptions != undefined && documentOptions != null) {
      params.options = documentOptions;
    }

    try {
      const applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
        "OfficeEditor",
        "LaunchEditOpen",
        params,
        locale
      );
      const invokeMethodResponse = JSON.parse(applicationResult);
      response = {
        officeEditorResult:
          invokeMethodResponse.apiStatus !== undefined
            ? invokeMethodResponse.apiStatus
            : OfficeEditorResultType.Failure,
        invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
      };
    } catch (invokeMethodError) {
      response = {
        officeEditorResult: OfficeEditorResultType.InvokeMethodFailure,
        invokeMethodResult: invokeMethodError.InvokeMethodResult,
      };
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  // ********************************************************************************************
  // Name:                authenticate
  // Description:         Called internally to authenticate.
  // - serverInfo:        Server specific info:
  //   - repository:   	The OE/NGD plugin
  //   - Url:               The base url for the Content Server
  //   - other parameters are optional
  //
  // Returns:
  // - officeEditorResult:    The Office Editor status. If unable to call invoke method,
  //                              officeEditorResult is always OfficeEditorResultType.InvokeMethodFailure
  // - invokeMethodResult:    The Invoke Method status. If able to call invoke method,
  //                              invokeMethodResult is always DesktopSupportAPI$.Constants.InvokeMethodResult.Success
  // ********************************************************************************************
  async function authenticate(serverInfo, authToken, locale) {
    let funcName = "authenticate";
    _LogStart(funcName, [{ serverInfo: serverInfo }, { authToken: authToken }, { locale: locale }]);

    const params = {
      repository: serverInfo.repository,
      authToken: authToken,
      Url: serverInfo.Url,
    };

    let response = undefined;
    try {
      const applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
        "OfficeEditor",
        "Authenticate",
        params,
        locale
      );
      const invokeMethodResponse = JSON.parse(applicationResult);
      response = {
        officeEditorResult: invokeMethodResponse.apiStatus,
        invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
      };
    } catch (invokeMethodError) {
      response = {
        officeEditorResult: OfficeEditorResultType.InvokeMethodFailure,
        invokeMethodResult: invokeMethodError.InvokeMethodResult,
      };
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  function GetOfficeEditorResponseError(editOpenErrorCode, defaultErrorMessage) {
    let errorMessage = "";
    const invokeMethodResult = editOpenErrorCode.invokeMethodResult;
    const officeEditorResult = editOpenErrorCode.officeEditorResult;

    if (invokeMethodResult !== DesktopSupportAPI$.Constants.InvokeMethodResult.Success) {
      switch (invokeMethodResult) {
        case DesktopSupportAPI$.Constants.InvokeMethodResult.BrowserExtensionNotFound:
          errorMessage = languageResources.BrowserExtensionNotFound;
          break;
        case DesktopSupportAPI$.Constants.InvokeMethodResult.ClientNotFound:
        case DesktopSupportAPI$.Constants.InvokeMethodResult.AppNotFound:
          errorMessage = languageResources.ClientNotFound;
          break;
        case DesktopSupportAPI$.Constants.InvokeMethodResult.DomainNotTrusted:
          errorMessage = languageResources.DomainNotTrusted;
          break;
        case DesktopSupportAPI$.Constants.InvokeMethodResult.MethodNotFound:
          errorMessage = languageResources.ClientMustUpgrade;
          break;
        case DesktopSupportAPI$.Constants.InvokeMethodResult.Error:
        case DesktopSupportAPI$.Constants.InvokeMethodResult.UnsupportedPlatform:
        default:
          if (defaultErrorMessage) {
            errorMessage = defaultErrorMessage;
          } else {
            errorMessage = languageResources.UnknownError;
          }
      }
    } else if (officeEditorResult !== OfficeEditorAPI$.Constants.OfficeEditorResult.Success) {
      switch (officeEditorResult) {
        case OfficeEditorAPI$.Constants.OfficeEditorResult.PrintApplicationNotAvailable:
          errorMessage = languageResources.PrintApplicationNotAvailable;
          break;
        case OfficeEditorAPI$.Constants.OfficeEditorResult.NoPrintersAvailable:
          errorMessage = languageResources.NoPrintersAvailable;
          break;
        case OfficeEditorAPI$.Constants.OfficeEditorResult.ClientMustUpgrade:
          errorMessage = languageResources.ClientMustUpgrade;
          break;
        case OfficeEditorAPI$.Constants.OfficeEditorResult.PluginNotFoundForUser:
          errorMessage = languageResources.PluginNotFoundForUser;
          break;
        case OfficeEditorAPI$.Constants.OfficeEditorResult.PluginNotFound:
        case OfficeEditorAPI$.Constants.OfficeEditorResult.Failure:
        default:
          if (defaultErrorMessage) {
            errorMessage = defaultErrorMessage;
          } else {
            errorMessage = languageResources.UnknownError;
          }
      }
    }

    return errorMessage;
  }

  async function PreparePluginAsync(serverInfo, authToken, locale) {
    let funcName = "PreparePluginAsync";
    _LogStart(funcName, [{ serverInfo: serverInfo }, { authToken: authToken }, { locale: locale }]);

    let doAction = false;
    let response = await lookupPlugin(serverInfo, locale);
    if (IsResponseSuccess(response)) {
      serverInfo.repository = response.pluginId;
      doAction = true;
    } else if (response.officeEditorResult == OfficeEditorResultType.PluginNotFoundForProxyUser) {
      const result2 = await connectProxyUserWrapperAsync(
        serverInfo,
        response.primaryecpluginid,
        locale
      );

      doAction = result2.doAction;
      response = result2.response;
      if (IsResponseSuccess(response)) {
        serverInfo.repository = result2.repository;
      }
    }

    if (doAction) {
      // Try to authenticate, but if there is a failure then just continue and the user will be prompted
      try {
        await authenticate(serverInfo, authToken, locale);
      } catch (error) {}
    } else {
      if (response.officeEditorResult == OfficeEditorResultType.PluginNotFound) {
        // otherwise try to register the plugin
        response = await registerOEPlugin(serverInfo, locale);
        if (response.officeEditorResult === OfficeEditorResultType.Success) {
          serverInfo.repository = response.pluginId;

          // Try to authenticate, but if there is a failure then just continue and the user will be prompted
          try {
            await authenticate(serverInfo, authToken, locale);
          } catch (error) {}
        }
      }
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  async function DoLaunchEditOpenAsync(
    serverInfo,
    documentId,
    targetVersionType,
    targetVersionId,
    openReadyOnly,
    authToken,
    documentOptions,
    locale
  ) {
    let funcName = "DoLaunchEditOpenAsync";
    _LogStart(funcName, [
      { serverInfo: serverInfo },
      { documentId: documentId },
      { targetVersionType: targetVersionType },
      { targetVersionId: targetVersionId },
      { openReadyOnly: openReadyOnly },
      { authToken: authToken },
      { documentOptions: documentOptions },
      { locale: locale },
    ]);

    let result;
    let tryLegacyEditOpen = false;

    result = await CheckClientVersionOkAsync(serverInfo, locale);
    if (!IsResponseSuccess(result)) {
      if (
        result.officeEditorResult == OfficeEditorResultType.InvokeMethodFailure ||
        result.officeEditorResult == OfficeEditorResultType.ClientMustUpgrade
      ) {
        return result;
      }
    }

    result = await PreparePluginAsync(serverInfo, authToken, locale);
    if (
      result.invokeMethodResult == DesktopSupportAPI$.Constants.InvokeMethodResult.MethodNotFound
    ) {
      tryLegacyEditOpen = true;
    } else if (result.officeEditorResult === OfficeEditorResultType.Success) {
      result = await launchEditOpen(
        serverInfo,
        documentId,
        targetVersionType,
        targetVersionId,
        openReadyOnly,
        documentOptions,
        locale
      );

      if (
        result.invokeMethodResult == DesktopSupportAPI$.Constants.InvokeMethodResult.MethodNotFound
      ) {
        tryLegacyEditOpen = true;
      }
    }

    if (tryLegacyEditOpen) {
      result = await launchEditOpenLegacy(
        serverInfo,
        documentId,
        targetVersionType,
        targetVersionId,
        openReadyOnly,
        documentOptions,
        locale
      );
    }

    _LogExit(funcName, "result", result);

    return result;
  }

  function IsResponseSuccess(response) {
    return (
      response.invokeMethodResult === DesktopSupportAPI$.Constants.InvokeMethodResult.Success &&
      response.officeEditorResult === OfficeEditorResultType.Success
    );
  }

  // ********************************************************************************************
  // Name:                DoPrintDocumentAsync
  // Description:         Called from a web page to print one document
  // Parameters:
  // - serverInfo:        Server specific info:
  //   - serverSignature:   The NGD serverSignature
  //   - Url:               The base url for the Content Server
  //   - other parameters are optional
  //
  // - authToken          Token to use to authntificate
  // - nodeId:            node ID of the document to be printed
  // - versionType:       Version type of the document to print (latest or specific)
  // - versionId:         ID of the version to print
  // - printerName:       Name of the printer to use
  // - options            Additional options
  // - locale:            The Content Server users locale
  //
  // Returns:
  // - officeEditorResult:    The Office Editor status. If unable to call invoke method,
  //                              officeEditorResult is always OfficeEditorResult_InvokeMethodFailure
  // - invokeMethodResult:    The Invoke Method status. If able to call invoke method,
  //                              invokeMethodResult is always InvokeMethodResult_Success
  //
  // ********************************************************************************************
  async function DoPrintDocumentAsync(
    serverInfo,
    authToken,
    nodeId,
    versionType,
    versionId,
    printerName,
    options,
    locale
  ) {
    let funcName = "DoPrintDocumentAsync";
    _LogStart(funcName, [
      { serverInfo: serverInfo },
      { authToken: authToken },
      { nodeId: nodeId },
      { versionType: versionType },
      { versionId: versionId },
      { printerName: printerName },
      { options: options },
      { locale: locale },
    ]);

    /* The required JSON
            "Param":
            {
                "repository": "EC or OE pluginId",
                "printer": "name of the printer to use",
                "nodeid": "the node id of the document to print"  
            }   
        */
    let response = await PreparePluginAsync(serverInfo, authToken, locale);
    if (response.officeEditorResult === OfficeEditorResultType.Success) {
      const pluginId = response.pluginId;
      const params = {
        repository: pluginId,
        printer: printerName,
        nodeid: nodeId,
        versiontype: versionType,
        versionid: versionId,
        options: options,
      };

      try {
        const applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
          "OfficeEditor",
          "PrintDocument",
          params,
          locale
        );
        const invokeMethodResponse = JSON.parse(applicationResult);
        response = {
          officeEditorResult: invokeMethodResponse.apiStatus,
          invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
        };
      } catch (invokeMethodError) {
        response = {
          officeEditorResult: OfficeEditorAPI$.Constants.OfficeEditorResult.InvokeMethodFailure,
          invokeMethodResult: invokeMethodError.InvokeMethodResult,
        };
      }
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  // ********************************************************************************************
  // Name:                DoAddToDocumentListAsync
  // Description:         Called from a web page to print one document
  // Parameters:
  // - serverInfo:        Server specific info:
  //   - serverSignature:   The NGD serverSignature
  //   - Url:               The base url for the Content Server
  //   - other parameters are optional
  //
  // - authToken          Token to use to authntificate
  // - nodeId:            List of node IDs to add to documents list
  // - locale:            The Content Server users locale
  //
  // Returns:
  // - officeEditorResult:    The Office Editor status. If unable to call invoke method,
  //                              officeEditorResult is always OfficeEditorResult_InvokeMethodFailure
  // - invokeMethodResult:    The Invoke Method status. If able to call invoke method,
  //                              invokeMethodResult is always InvokeMethodResult_Success
  //
  // ********************************************************************************************
  async function DoAddToDocumentListAsync(serverInfo, authToken, nodeIds, locale) {
    let funcName = "DoAddToDocumentListAsync";
    _LogStart(funcName, [
      { serverInfo: serverInfo },
      { authToken: authToken },
      { nodeId: nodeIds },
      { locale: locale },
    ]);

    let response = await PreparePluginAsync(serverInfo, authToken, locale);

    if (IsResponseSuccess(response)) {
      const pluginId = response.pluginId;

      for (i = 0; i < nodeIds.length; i++) {
        var params = {
          pluginid: pluginId,
          docid: nodeIds[i],
        };
        response = await AddToDocumentList(params, locale);

        if (response.officeEditorResult != OfficeEditorResultType.Success) {
          break;
        }
      }
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  //Internal method to add to documents list.
  async function AddToDocumentList(params, locale) {
    let funcName = "AddToDocumentList";
    _LogStart(funcName, [{ params: params }, { locale: locale }]);
    try {
      const applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
        "OfficeEditor",
        "AddToDocumentList",
        params,
        locale
      );
      const invokeMethodResponse = JSON.parse(applicationResult);
      response = {
        officeEditorResult: invokeMethodResponse.apiStatus,
        invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
      };
    } catch (invokeMethodError) {
      response = {
        officeEditorResult: OfficeEditorAPI$.Constants.OfficeEditorResult.InvokeMethodFailure,
        invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Error,
      };
    }
    return response;
  }

  // ********************************************************************************************
  // Name:                connectProxyUserAsync
  // Description:         Attempts connect as a proxy user, registering as necessary.
  //
  // Parameters:
  // - serverInfo:        Server specific info:
  //   - userID:              The primary user running as
  //   - targetUserID:   	  	(optional) The user to proxy running as
  // - PluginID:   		The Enterprise Connect or OfficeEditor plugin id that is configured on the client for the current server/user
  //
  // Returns:
  // - officeEditorResult:    The Office Editor status. If unable to call invoke method,
  //                              officeEditorResult is always OfficeEditorResultType.InvokeMethodFailure
  // - invokeMethodResult:    The Invoke Method status. If able to call invoke method,
  //                              invokeMethodResult is always DesktopSupportAPI$.Constants.InvokeMethodResult.Success
  // - primaryecpluginid:     The Enterprise Connect plugin id for the primary user for the current server.
  //
  // ********************************************************************************************
  async function connectProxyUserAsync(serverInfo, locale) {
    //  The required JSON
    // "Param":
    // 	{
    // 		"PrimaryECPluginID": "EC plugin ID",
    // 		"userid": "Primary user id"
    // 		"proxyuserid": "Proxy user id"
    // 	}

    let funcName = "connectProxyUserAsync";
    _LogStart(funcName, [{ serverInfo: serverInfo }, { locale: locale }]);

    const params = {
      PrimaryECPluginID: serverInfo.primaryecpluginid,
      userid: serverInfo.userID,
    };
    if (serverInfo.targetUserID) {
      params.proxyuserid = serverInfo.targetUserID;
    }

    let response = undefined;
    try {
      const applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
        "EnterpriseConnect",
        "ConnectProxyUser",
        params,
        locale
      );
      const ECResult = JSON.parse(applicationResult);
      response = {
        officeEditorResult: ECResult.Status,
        invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
        proxyOERepositoryID: ECResult.ProxyOERepositoryID,
        proxyECPluginID: ECResult.ProxyECPluginID,
      };
    } catch (invokeMethodError) {
      response = {
        officeEditorResult: OfficeEditorResultType.InvokeMethodFailure,
        invokeMethodResult: invokeMethodError.InvokeMethodResult,
      };
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  async function connectProxyUserWrapperAsync(serverInfo, primaryecpluginid, locale) {
    let funcName = "connectProxyUserWrapperAsync";
    _LogStart(funcName, [
      { serverInfo: serverInfo },
      { primaryecpluginid: primaryecpluginid },
      { locale: locale },
    ]);

    let doAction = false;
    let repository;
    let pluginId;
    serverInfo.primaryecpluginid = primaryecpluginid;
    let response = await connectProxyUserAsync(serverInfo, locale);
    if (IsResponseSuccess(response)) {
      repository = response.proxyOERepositoryID;
      pluginId = response.proxyECPluginID;
      doAction = true;
    }

    const result = {
      response: response,
      doAction: doAction,
      repository: repository,
      pluginId: pluginId,
    };

    _LogExit(funcName, "result", result);

    return result;
  }

  async function SendMailImplAsync(pluginId, itemIDs, sendAsLink, locale) {
    let funcName = "connectProxyUserWrapperAsync";
    _LogStart(funcName, [
      { pluginId: pluginId },
      { itemIDs: itemIDs },
      { sendAsLink: sendAsLink },
      { locale: locale },
    ]);

    var params = {
      PluginID: pluginId,
      PluginItemIDs: itemIDs,
      SendAsLink: sendAsLink,
    };
    try {
      const applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
        "EnterpriseConnect",
        "SendMail",
        params,
        locale
      );
      const ECResult = JSON.parse(applicationResult);
      response = {
        officeEditorResult:
          ECResult.Status !== undefined ? ECResult.Status : OfficeEditorResultType.Failure,
        invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
      };
    } catch (invokeMethodError) {
      response = {
        officeEditorResult: OfficeEditorAPI$.Constants.OfficeEditorResult.InvokeMethodFailure,
        invokeMethodResult: invokeMethodError.InvokeMethodResult,
      };
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  // ********************************************************************************************
  // Name:                DoSendMailAsAttachmentAsync
  // Description:         Called from a web page to print one document
  // Parameters:
  // - serverInfo:        Server specific info:
  //   - serverSignature:   The NGD serverSignature
  //   - Url:               The base url for the Content Server
  //   - other parameters are optional
  // - nodeId:            List of node IDs to email
  // - locale:            The Content Server users locale
  //
  // Returns:
  // - officeEditorResult:    The Office Editor status. If unable to call invoke method,
  //                              officeEditorResult is always OfficeEditorResult_InvokeMethodFailure
  // - invokeMethodResult:    The Invoke Method status. If able to call invoke method,
  //                              invokeMethodResult is always InvokeMethodResult_Success
  //
  // ********************************************************************************************
  async function DoSendMailAsAttachmentAsync(serverInfo, itemIDs, sendAsLink, locale) {
    let funcName = "DoSendMailAsAttachmentAsync";
    _LogStart(funcName, [
      { serverInfo: serverInfo },
      { itemIDs: itemIDs },
      { sendAsLink: sendAsLink },
      { locale: locale },
    ]);

    let doAction = false;
    let response = await lookupECPlugin(serverInfo, locale);
    let pluginId;

    if (IsResponseSuccess(response)) {
      pluginId = response.pluginId;
      doAction = true;
    } else if (response.officeEditorResult == OfficeEditorResultType.PluginNotFoundForProxyUser) {
      const result = await connectProxyUserWrapperAsync(
        serverInfo,
        result.primaryecpluginid,
        locale
      );
      doAction = result.doAction;
      response = result.response;
      if (IsResponseSuccess(response)) {
        pluginId = result.pluginId;
      }
    }

    if (doAction) {
      const ECResult = await SendMailImplAsync(pluginId, itemIDs, sendAsLink, locale);
      response = {
        officeEditorResult: ECResult.officeEditorResult,
        invokeMethodResult: ECResult.invokeMethodResult,
      };
    }
    _LogExit(funcName, "response", response);
    return response;
  }

  async function lookupECPlugin(serverInfo, locale) {
    //  The required JSON
    // "Param":
    // 	{
    // 		"ServerSignature": "EC server signature",
    // 		"ServerUrl": "The url of the server"
    // 		"userid": "The user id running as"
    // 		"proxyuserid": "The proxy user id running as"
    // 	}
    let funcName = "lookupECPlugin";
    _LogStart(funcName, [{ serverInfo: serverInfo }, { locale: locale }]);

    const params = {
      ServerSignature: serverInfo.serverSignature,
      ServerUrl: serverInfo.Url,
      userid: serverInfo.userID,
    };
    if (serverInfo.targetUserID) {
      params.proxyuserid = serverInfo.targetUserID;
    }

    let response = undefined;
    try {
      const applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
        "EnterpriseConnect",
        "LookupPlugin",
        params,
        locale
      );
      const ECResult = JSON.parse(applicationResult);
      if (ECResult.PluginID) {
        response = {
          officeEditorResult:
            ECResult.Status !== undefined ? ECResult.Status : OfficeEditorResultType.Failure,
          invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
          pluginId: ECResult.PluginID,
        };
      } else {
        response = {
          officeEditorResult:
            ECResult.Status !== undefined
              ? ECResult.Status === 0
                ? OfficeEditorResultType.Failure
                : ECResult.Status
              : OfficeEditorResultType.Failure,
          invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
          primaryecpluginid: ECResult.PrimaryECPluginID,
        };
      }
    } catch (invokeMethodError) {
      response = {
        officeEditorResult: OfficeEditorResultType.InvokeMethodFailure,
        invokeMethodResult: invokeMethodError.InvokeMethodResult,
      };
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  async function DoEnterpriseConnectViewLegacyAsync(serverInfo, options, PluginItemID, locale) {
    let funcName = "DoEnterpriseConnectViewLegacyAsync";
    _LogStart(funcName, [
      { serverInfo: serverInfo },
      { options: options },
      { PluginItemID: PluginItemID },
      { locale: locale },
    ]);

    const params = {
      ServerSignature: serverInfo.serverSignature,
      ServerUrl: serverInfo.Url,
      PluginItemID: PluginItemID,
    };
    let methodToUse;
    if (options.LaunchInExplorer == true) {
      methodToUse = "LaunchExplorer"; //Explorer view
    } else {
      methodToUse = "BrowseFolder"; //compact view
    }
    let response = undefined;
    try {
      const applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
        "EnterpriseConnect",
        methodToUse,
        params,
        locale
      );
      const ECResult = JSON.parse(applicationResult);
      response = {
        officeEditorResult:
          ECResult.Status !== undefined ? ECResult.Status : OfficeEditorResultType.Failure,
        invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
      };
    } catch (invokeMethodError) {
      response = {
        officeEditorResult: OfficeEditorResultType.InvokeMethodFailure,
        invokeMethodResult: invokeMethodError.InvokeMethodResult,
      };
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  // ********************************************************************************************
  // Name:                DoEnterpriseConnectViewAsync
  // Description:         Called from a web page to open EC view
  // Parameters:
  // - serverInfo:        Server specific info:
  //   - serverSignature:   The NGD serverSignature
  //   - ServerUrl:               The base url for the Content Server
  //   - other parameters are optional
  // - options
  //      boolean LaunchInExplorer is true "LaunchExplorer" will be called otherwise "BrowseFolder"
  // PluginItemID       ItemId to navigate on startup
  // locale:            The Content Server users locale
  //
  // Returns:
  // - officeEditorResult:    The Office Editor status. If unable to call invoke method,
  //                              officeEditorResult is always OfficeEditorResult_InvokeMethodFailure
  // - invokeMethodResult:    The Invoke Method status. If able to call invoke method,
  //                              invokeMethodResult is always InvokeMethodResult_Success
  //
  // ********************************************************************************************
  async function DoEnterpriseConnectViewAsync(serverInfo, options, PluginItemID, locale) {
    let funcName = "DoEnterpriseConnectViewAsync";
    _LogStart(funcName, [
      { serverInfo: serverInfo },
      { options: options },
      { PluginItemID: PluginItemID },
      { locale: locale },
    ]);

    let params = {
      PluginItemID: PluginItemID,
      iscompactview: true,
      userid: serverInfo.userID,
    };
    if (serverInfo.targetUserID) {
      params.proxyuserid = serverInfo.targetUserID;
    }

    let response = undefined;
    let tryLegacyECView = false;
    let doAction = false;
    let pluginId;

    let ECResult = await lookupECPlugin(serverInfo, locale);
    if (IsResponseSuccess(ECResult)) {
      pluginId = ECResult.pluginId;
      doAction = true;
    } else if (ECResult.officeEditorResult == OfficeEditorResultType.PluginNotFound) {
      tryLegacyECView = true;
    } else if (ECResult.officeEditorResult == OfficeEditorResultType.PluginNotFoundForProxyUser) {
      const result = await connectProxyUserWrapperAsync(
        serverInfo,
        ECResult.primaryecpluginid,
        locale
      );
      doAction = result.doAction;
      response = result.response;
      if (IsResponseSuccess(response)) {
        pluginId = result.pluginId;
      }
    } else {
      response = {
        officeEditorResult: ECResult.officeEditorResult,
        invokeMethodResult: ECResult.invokeMethodResult,
      };
    }

    if (doAction && !tryLegacyECView) {
      let methodToUse = "EnterpriseConnectView";
      if (options.LaunchInExplorer == true) {
        params.iscompactview = false;
      }
      params.pluginID = pluginId;
      try {
        const applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
          "EnterpriseConnect",
          methodToUse,
          params,
          locale
        );
        const ECResult = JSON.parse(applicationResult);

        if (
          ECResult.invokeMethodResult ==
          DesktopSupportAPI$.Constants.InvokeMethodResult.MethodNotFound
        ) {
          tryLegacyECView = true;
        } else {
          response = {
            officeEditorResult:
              ECResult.Status !== undefined ? ECResult.Status : OfficeEditorResultType.Failure,
            invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
          };
        }
      } catch (invokeMethodError) {
        if (
          invokeMethodError.InvokeMethodResult ==
          DesktopSupportAPI$.Constants.InvokeMethodResult.MethodNotFound
        ) {
          tryLegacyECView = true;
        } else {
          response = {
            officeEditorResult: OfficeEditorResultType.InvokeMethodFailure,
            invokeMethodResult: invokeMethodError.InvokeMethodResult,
          };
        }
      }
    }

    if (tryLegacyECView) {
      response = await DoEnterpriseConnectViewLegacyAsync(
        serverInfo,
        options,
        PluginItemID,
        locale
      );
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  // ********************************************************************************************
  // Name:                GetAvailablePrintersAsync
  // Description:         Called from a web page to retrieve list of available printers
  // Parameters:
  // - locale:            The Content Server users locale
  //
  // Returns:
  // - officeEditorResult:    The Office Editor status. If unable to call invoke method,
  //                              officeEditorResult is always OfficeEditorResult_InvokeMethodFailure
  // - invokeMethodResult:    The Invoke Method status. If able to call invoke method,
  //                              invokeMethodResult is always InvokeMethodResult_Success
  //
  // ********************************************************************************************
  async function GetAvailablePrintersAsync(serverInfo, locale) {
    let funcName = "GetAvailablePrintersAsync";
    _LogStart(funcName, [{ serverInfo: serverInfo }, { locale: locale }]);

    let response;
    try {
      const applicationResult = await DesktopSupportAPI$.InvokeMethodAsync(
        "OfficeEditor",
        "GetAvailablePrinters",
        undefined, //Get Available printer has no params
        locale
      );
      const OEResult = JSON.parse(applicationResult);
      response = {
        officeEditorResult: OEResult.apiStatus, // OfficeEditorResult_* (Success, Failure, InvokeMethodFailure, etc.)
        invokeMethodResult: DesktopSupportAPI$.Constants.InvokeMethodResult.Success,
        installedPrinters: OEResult.installedPrinters,
      };
    } catch (invokeMethodError) {
      response = {
        officeEditorResult: OfficeEditorAPI$.Constants.OfficeEditorResult.InvokeMethodFailure,
        invokeMethodResult: invokeMethodError.InvokeMethodResult,
      };
    }

    _LogExit(funcName, "response", response);

    return response;
  }

  function GetLoggingEnable() {
    if (DesktopSupportAPI$ !== null && DesktopSupportAPI$?.GetLoggingEnable()) {
      return true;
    } else {
      return localStorage.getItem("opentext.officeeditor.logging") === "true";
    }
  }

  function EnableLogging(set) {
    return localStorage.setItem("opentext.officeeditor.logging", set ? true : false);
  }

  return {
    GetLoggingEnable: GetLoggingEnable,
    EnableLogging: EnableLogging,
    DoLaunchEditOpenAsync: DoLaunchEditOpenAsync,
    DoPrintDocumentAsync: DoPrintDocumentAsync,
    DoAddToDocumentListAsync: DoAddToDocumentListAsync,
    DoSendMailAsAttachmentAsync: DoSendMailAsAttachmentAsync,
    DoEnterpriseConnectViewAsync: DoEnterpriseConnectViewAsync,
    GetAvailablePrintersAsync: GetAvailablePrintersAsync,
    PreparePluginAsync: PreparePluginAsync,
    IsResponseSuccess: IsResponseSuccess,
    GetOfficeEditorResponseError: GetOfficeEditorResponseError,
    Constants: Constants,
  };
})();

if (OfficeEditorAPI$.GetLoggingEnable()) {
  console.log("OfficeEditorAPI");
}
