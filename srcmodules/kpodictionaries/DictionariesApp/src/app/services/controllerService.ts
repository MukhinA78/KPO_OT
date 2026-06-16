/**
 * Сервис содержащий функции вызова конечных эндпоинтов.
*/
import { Injectable, Inject,  } from '@angular/core';
import { CookieService } from 'ngx-cookie-service';
import { Dictionary } from '../app.component';
//import * as Promise from 'bluebird';
declare var $: any;

@Injectable({
  providedIn: 'root',
})

export class ControllerService {

  otcsticket:any = null;
  otlogin:string = "MukhiAl";//"Test2";
  otpassword:string = "Qwerty6677!!";//"P@$$w0rd2!";
  authUrl:string = "/api/v1/auth";
  otTicket:any = null;
  urlPrefix:string = "https://tstdoc11.kio.kz/otcs/cs.exe";

  constructor(/*private http: HttpClient,*/ private cookieService: CookieService) {

    this.otcsticket = decodeURIComponent(this.cookieService.get('LLCookie'));

    if (this.otcsticket) {

      const protocol = window.location.protocol;
      const hostname = window.location.hostname;
      this.urlPrefix = `${protocol}//${hostname}/otcs/cs.exe`;
    }
  }

  /**
  * Метод получения списка записей для конкретного справочника.
  */
  getDictionaryData(id:number, page:number, limit:number, filters:any):any {

    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/GetDictionaryDataForUI/${id}`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {
          page: page,
          limit: limit,
          filtersData:JSON.stringify(filters)
        }
      }))
      .then(function(res) {
        
        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        return Promise.resolve({"ok":true,"data":res.results.data, "errMsg":null});
      })
      .catch(function(e) {

        return Promise.resolve({"ok":false,"data": null, "errMsg":e.responseJSON.error})
      })
    })
  }

  /**
  * Метод экспортирта выбранного справочника в XLSX.
  */
  exportToXlsx(id:number, tableName:string, filters:any):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/exportToXlsx/${id}/${tableName}`,
        headers: {

					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {
          filtersData:JSON.stringify(filters)
        }
      }))
      .then(function(res) {

        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }

        return Promise.resolve({"ok":true,"data":res.results, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения списка столбцов конкретного справочника.
  */
  getDictionaryColumns(id:number):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/getDictionaryColumns/${id}`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {}
      }))
      .then(function(res) {

        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        return Promise.resolve({"ok":true,"data":res.results, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения списка полномочий для записи справочника.
  */
  getPermissionsForRecord(dictId:number, recordId:number):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/GetPermissionsForRecord`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {
          dictId: dictId,
          recordId: recordId
        }
      }))
      .then(function(res) {
        
        if (!res.results.OK) {

          throw new Error(res.errMsg);
        }
        return Promise.resolve({"ok":true,"data":res.results.value, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод для создания полномочий на записи справочника .
  */
  addPermissionForRecord(dictId:number, recordId:number, roleId:number, roleName:string):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/addPermission`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {
          dictId: dictId,
          recordId: recordId,
          roleId: roleId,
          rolename: roleName
        }
      }))
      .then(function(res) {
        
        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }

        return Promise.resolve({"ok":true,"data":res.results.data, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод удаления из списка полномочий для записи справочника.
  */
  delPermissionsForRecord(dictId:number, recordId:number, roleId:number):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/DelPermissionsForRecord`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {
          dictId: dictId,
          recordId: recordId,
          roleId: roleId
        }
      }))
      .then(function(res) {
        
        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        return Promise.resolve({"ok":true, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения отображаемого значения для записи справочника.
  */
  getRecordDisplayValue(dictionaryId:number, id:number, integratedObj:any):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "GET",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/GetRecordDisplayValue`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {
          dictionaryID:dictionaryId,
          id:id
        }
      }))
      .then(function(res) {
        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        if (integratedObj) {
          
          integratedObj["displayValue"] = res.results.data.replaceAll(" \\n", ", \r\n");
          return Promise.resolve(integratedObj);
        } else {

          return Promise.resolve({"ok":true,"data":res.results.data, "errMsg":null});
        }
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод обновления структуры справочника.
  */
  updateDictionaryStructure(dictionaryId:number, dictData:any, oldDictData:any):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/UpdateDictionaryStructure/${dictionaryId}`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {
          DictData: JSON.stringify(dictData),
          OldDictData: JSON.stringify(oldDictData)
        }
      }))
      .then(function(res) {
        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }

        return Promise.resolve({"ok":true,"data":res.results.data, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод сохранения/создания структуры справочника "Новый справочник".
  */
  saveDictionaryStructure(dictData:any):any {
    
    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/SaveDictionaryStructure`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {
          DictData: JSON.stringify(dictData)
        }
      }))
      .then(function(res) {
        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }

        return Promise.resolve({"ok":true,"data":res.results.data, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения фильтров для каскадной структуры справочников.
  */
  getCascadeFilters(primaryDictionaryId:number, secondaryDictionaryId:number):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/getCascadeFilters/${primaryDictionaryId}/${secondaryDictionaryId}`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				}
      }))
      .then(function(res) {

        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        
        return Promise.resolve({"ok":true,"data":res.results.GridData, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения полей указанного справочника.
  */
  getDictionaryAttrs(dictionaryId:number):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/getDictionaryAttrs/${dictionaryId}`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				}
      }))
      .then(function(res) {

        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        
        return Promise.resolve({"ok":true,"data":res.results.data, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод сохранения/обновления иерархической/каскадной структуры справочников.
  */
  saveCascadeStructure(dictionaryId:number, jsonStrData:string):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/saveCascadeStructure/${dictionaryId}`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {
          json_data: jsonStrData
        }
      }))
      .then(function(res) {

        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        
        return Promise.resolve({"ok":true,"data":res.results.data, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод сохранения/обновления фильтра в  иерархической/каскадной структуры справочника.
  */
  saveCascadeFilter(jsonStrData:string):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/saveCascadeFilter`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {
          json_data: jsonStrData
        }
      }))
      .then(function(res) {

        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        
        return Promise.resolve({"ok":true,"data":res.results.data, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения структуры указанного справочника.
  */
  getDictionaryStructure(dictionaryId:number):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "GET",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/GetDictionaryStructure/${dictionaryId}`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				}
      }))
      .then(function(res) {

        if (!res.results.OK) {

          throw new Error(res.errMsg);
        }
        
        return Promise.resolve({"ok":true,"data":res.results.value, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения структуры указанного справочника.
  */
  deleteDictionaryStructure(dictionaryId:number, tableName:string):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/DeleteDictionaryStructure/${dictionaryId}`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {
          table_name: tableName
        }
      }))
      .then(function(res) {

        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        
        return Promise.resolve({"ok":true, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения корневых справочников в иерархической/каскадной структуры
  */
  getMainDictionaries(dictionaryId:number):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/getMainDictionaries/${dictionaryId}`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				}
      }))
      .then(function(res) {

        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        
        return Promise.resolve({"ok":true, data: res.results.GridData, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения отображаемого значения для записи справочника.
  */
  getUserGroupDisplayValue(id:number, integratedObj:any):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "GET",
        url: `${this.urlPrefix}/api/v2/kpomembers/GetDisplayName/${id}`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				}
      }))
      .then(function(res) {
        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        if ( integratedObj) {

          integratedObj["displayValue"] = res.results.data;
          return Promise.resolve(integratedObj);
        } else {

          return Promise.resolve({"ok":true,"data":res.results.data, "errMsg":null});
        }
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения списка столбцов конкретного справочника.
  */
  deleteRecord(recordId:any, pk:string, tableName:string):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/DeleteRecord`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {dictTableName:tableName, pk:pk, recordId:recordId}
      }))
      .then(function(res) {
        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        return Promise.resolve({"ok":true,"data":res.results, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }
  
  /**
   * Метод получения списка списка существующих справочников.
  */
  getDictionaries():any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "GET",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/getDictionaries`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {nameFilterData:""}
      }))
      .then(function(res) {
        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        return Promise.resolve({"ok":true,"data":res.results.data, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод импорта данных справочника в файл.
  */
  async importDictionaryData(file:any, data:any):Promise<any> {

    let that = this;
    const toBase64 = (file:any) => new Promise((resolve, reject) => {
        const reader = new FileReader();
        reader.readAsDataURL(file);
        reader.onload = () => resolve(reader.result);
        reader.onerror = reject;
    });

    if (file) {

      const base64content:any = await toBase64(file);
      return this.getAuthToken(this.otcsticket)
      .then((res:any) => {
        
        return Promise.resolve($.ajax({
          type: "POST",
          url: `${this.urlPrefix}/api/v2/kpodictionaries/importDictionaryDataFromFile`,
          headers: {
            OTCSticket: decodeURIComponent(res.ticket)
          },
          data: {
            base64content:base64content,
            fileName: file.name,
            header: JSON.stringify(data)
          }
        }))
        .then(function(res) {

          return Promise.resolve({"ok":true, "errMsg":null});
        })
        .catch(function(e) {

          return that.getResponseError(e);
        })
      })
    }

    return Promise.resolve({"ok":false,"errMsg":"Bad file."})
  }

  /**
   * Метод экпорта справочника в файл.
  */
  exportDictionary(dictionary:any):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/exportDictionaryToFile/${dictionary.id}`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				}
      }))
      .then(function(res) {

        const aElement = document.createElement('a');
        var today = new Date();
        const fileName = `${today.toISOString().substring(0, 10)}_${dictionary.dysplay_name}.xml`;
        aElement.setAttribute('download', fileName);
        const href = URL.createObjectURL(new Blob([res], { type: 'text/plain' }));
        aElement.href = href;
        document.body.appendChild(aElement);
        aElement.click();
        document.body.removeChild(aElement);
        return Promise.resolve({"ok":true, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод тимпорта справочника из файла.
  */
  async importDictionary(file:any):Promise<any> {
    
    let that = this;
    const toBase64 = (file:any) => new Promise((resolve, reject) => {
        const reader = new FileReader();
        reader.readAsDataURL(file);
        reader.onload = () => resolve(reader.result);
        reader.onerror = reject;
    });

    if (file) {

      const base64content:any = await toBase64(file);
      return this.getAuthToken(this.otcsticket)
      .then((res:any) => {
        
        return Promise.resolve($.ajax({
          type: "POST",
          url: `${this.urlPrefix}/api/v2/kpodictionaries/importDictionaryFromFile`,
          headers: {
            OTCSticket: decodeURIComponent(res.ticket)
          },
          data: {
            base64content:base64content,
            fileName: file.name
          }
        }))
        .then(function(res) {
          return Promise.resolve({"ok":true, "errMsg":null});
        })
        .catch(function(e) {

          return that.getResponseError(e);
        })
      })
    }

    return Promise.resolve({"ok":false,"errMsg":"Bad file."})
  }

  /**
   * Метод добавления/обновления записи справочника.
  */
  saveDictionaryRecord(pk:string, pkValue:any, dataForSave:any) {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/saveValue`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {"pk":pk, "pkValue": (pkValue) ? pkValue : undefined, "data":JSON.stringify([dataForSave])}
      }))
      .then(function(res) {

        if (!res.results.OK) {

          throw new Error(res.errMsg);
        }
        return Promise.resolve({"ok":true, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }
  
  /**
   * Метод получения данных необходимых для инициализации приложения.
  */
  getInitialData():any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "GET",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/getInitialData`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {nameFilterData:""}
      }))
      .then(function(res) {

        if (!res.results.ok) {

          throw new Error(res.errMsg);
        }
        return Promise.resolve({"ok":true,"data":res.results.data, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения полей справочника для создания/редактирования записи.
  */
  getDictionaryFieldsForUI(pk:string, pkValue:string, dictID:string, dictTableName:string):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}/api/v2/kpodictionaries/getDictionaryFieldsForUI`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {pk:pk, pkValue:pkValue, dictID:dictID, dictTableName:dictTableName}
      }))
      .then(function(res) {

        if (!res.results.OK) {

          throw new Error(res.errMsg);
        }
        return Promise.resolve({"ok":true,"data":res.results, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения списка пользователей.
  */
  getUsers(query:string, page:number = 1, limit:number = 20):any {

    let that = this;
    return this.getAuthToken(this.otcsticket)
    .then((res:any) => {
      
      return Promise.resolve($.ajax({
        type: "GET",
        url: `${this.urlPrefix}/api/v2/kpomembers`,
        headers: {
					OTCSticket: decodeURIComponent(res.ticket)
				},
        data: {
          "query": query,
          "limit":(limit)?limit:0,
          "page": (page)?page:0
        }
      }))
      .then(function(res) {
        
        let resObj:any = {
          data:[], 
          total_count : res.collection.paging.total_count, 
          page : res.collection.paging.page, 
          limit : res.collection.paging.limit};

        for (let item of res.results) {
          resObj.data.push(item.data.properties);
        }

        return Promise.resolve({"ok":true,"data":resObj, "errMsg":null});
      })
      .catch(function(e) {

        return that.getResponseError(e);
      })
    })
  }

  /**
   * Метод получения токена авторизации по логин/пароль либо взять из куки.
  */
  getAuthToken(data: any):any {
    
    var self = this;
    if (!this.otcsticket) {
      return Promise.resolve($.ajax({
        type: "POST",
        url: `${this.urlPrefix}${this.authUrl}`,
        data: {
          username: this.otlogin,
          password: this.otpassword
        }
      }))
      .then(function(res) {
        self.otcsticket = res.ticket;
        res['ok'] = true;
        return Promise.resolve(res)
      })
      .catch(function(e){
        return Promise.resolve({"ok":false,"errMsg":"Error in process get OT ticket."})
      })
    } else {
      return Promise.resolve({"ok":true, "ticket":this.otcsticket})
    }
  }

  getResponseError(e:any):any {

    if (e.responseJSON && e.responseJSON.error) {
      return Promise.resolve({"ok":false,"data": null, "errMsg":e.responseJSON.error})
    }
    return Promise.resolve({"ok":false,"data": null, "errMsg":e.message});
  }
}