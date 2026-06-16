# CDTS Integration

## CdtsApiUtils
Объект-обёртка API системы CDTS:
-  GetReplicationJournal(Object prgCtx, Dynamic lastSuccessId = undefined) - обеспечивает вызов метода по url "https://cdtsapitst/ReplicationJournal/2?startFromNext=2", 
- GetAttachment(Object prgCtx, Dynamic id, Dynamic tenant) - обеспечивает вызов метода по url "https://cdtsapitst/SalesInvoice/Smr/1/AttachmentAsJson"
- GetAcceptanceAct(Object prgCtx, Dynamic id) - обеспечивает вызов метода по url "https://cdtsapitst/AcceptanceAct/10"
- GetSalesInvoice(Object prgCtx, Dynamic id, Dynamic tenant) - обеспечивает вызов метода по url "https://cdtsapitst/SalesInvoice/Smr/1"
Для каждого метода в объекте есть тесты. 
Кроме того, можно воспользоваться флагом:
    "Boolean _isStub = FALSE" 
Т.е. использовать загшлушку - не обращаться к API CDTS вообще, если нужно проверить работоспособность на фейковых данных.

## CdtsLoader
Объект-загрузчик, который используется для получения репликаций из CDTS.
- Execute - , который вызывается агентом-кроном. Получает настройки из БД ECM, использует их для обращения к CDTS (через CdtsApiUtils) для получения новых репликаций. Если новые репликации есть, то они будут добавлены в таблицу CDTS_Integration, а настройки ECM обновятся (дата последней репликации и ид последней полученной репликации). 

**Важно:** Обновление настроек и сохранение репликаций происходит в 1транзакции, т.е. если не получится обновить настройки, то и вставка данных будет откатана.

## CdtsProcessor
Объект-обработчик, который используется для обработки репликаций, полученнных загрузчиком.
- Execute - основной метод, который вызывается агентом-кроном.

- GetNotProcessedReplications(Object prgCtx) - получение записей репликаций, которые должны быть обработаны. Это либо только созданные записи, либо те, что были обработаны с ошибкой, и подошло время их обработать.
- GetCdtsDataByReplication(Object prgCtx, Assoc replication) - метод, который предоставляет данные из CDTS по репликации. Для Акта - атрибуты акта, для инвойса - атрибуты инвойса и файла   для создания аттачмента:

    retVal.cdtsDocData // данные атрибутов для workspace
    retVal.cdtsAttachmentData //данные для создания/обновления attachment, для актов неактуально(undefined)

 - _ProcessingCdtsReplication(Object prgCtx, Assoc replication, Assoc cdtsData, List businessResipients) - метод для обработки данных по каждой репликации. Для каждой репликации создаётся своя транзакция. Создаётся/обновляется workspace, обновляются данные репликации в таблице CDTS_Integration, при создании добавляются записи в таблицу CDTS_Node_Relations.

    Для создания/обновления использутся методы:
    - CreateAct(Object prgCtx, Assoc cdtsData, Object acceptanceActService)
    - UpdateAct(Object prgCtx, DAPINODE node, Assoc cdtsData, Object acceptanceActService)
    - CreateInvoice(Object prgCtx, Assoc cdtsData, String tenant, Object invoiceService)
    - UpdateInvoice(Object prgCtx, DAPINODE node, Assoc cdtsData, String tenant, Object invoiceService)
    
    **Параметры в методах:**
     - cdtsData - данные, полученные из CDTS (то, что вернул GetCdtsDataByReplication)
     - acceptanceActService, invoiceService - сервисы, описаны ниже
     - node - нода (workspace), которую обновляем, если репликация на обновление
     - tenant - тип инвойса (Cpc, Smr, Org)

    Для обновления данных репликации в случае успешного создания/обновления используется метод:
    - UpdateReplication(prgCtx, replication, nodeId, isNewNode, notUpdatedFields,  errorMessage, Boolean transaction), где
        - replication - данные обрабатываемой репликации
        - nodeId - id созданной или обновлённой ноды(workspace)
        - isNewNode - нода только что создана? (в этом случае в методе происходит вставка данных в таблицу CDTS_Node_Relations)
        - notUpdatedFields данные о атрибутах, значения которых не удалось проставить в workspace - в случае расхождений словарей ECM и CDTS
        - errorMessage - сообщение об ошибке (речь об ошибках, которые не помешали созданию/обновлению, warnings, потому что при наличии её всё равно проставляется флаг IsDone в CDTS_Integration)
        - transaction - открывать ли транзакцию

    Для обновления данных репликации в случае ошибок используется метод:
    - SetErrorMessage(Object prgCtx, Assoc replication, String errorMessage, Boolean isSkipped), где:
        - replication - данные обрабатываемой репликации
        - errorMessage - сообщение об ошибке
        - isSkipped - флаг (в таблице CDTS_Integration), если true, то запись была пропущена по причине того, что workspace запущен на маршруте

Другие вспомогательные методы:
- CdtsNotFoundHandler(Object prgCtx, Assoc replication) - если по репликации не удалось получить данные (по каким-то причинам данных в CDTS нет, получаем code 404), то такая репликация считается обработанной - IsDone проставляется true, но в таблицу CDTS_Integration записывается ошибка "CDTS Document is not found", и в логах появится ошибка.
- _SendNotificationToSupport(Object prgCtx) - отправляет сообщение об ошибках интеграции в support: если настройка "Recipient error integration" задана, то уведомление отправляется на этот заданный адрес, иначе - на ecm_support (шаблон уведомления: "CdtsIntegrationError").
- _GetBusinessRecipients(Object prgCtx) - метод, который по заданной настройке "Recipient notification" (группа пользователей) возвращает все email-ы, на которые будет отправлено уведомление.

## **KPOMarketingWorkspaceSubsystem**
Базовый Subsystem для сервисов SalesInvoiceService и AcceptanceActService. Возможно наследование для других workspace, содержит общие методы для создания, обновления и т.п.

В наследниках обязательно должны быть переопределены поля:

- String NameService - наименование сервиса (SalesInvoiceService, AcceptanceActService)
- String TemplateNickName - никнейм шаблона для создания workspace
- String ParentNickName - никнейм родительской папки, в которой будет создан workspace
- String CategoryNickName - никнейм категории workspace
- String AttachmentFolderName - наименование каталога, в котором будет создан atttachment в методе CreateAttachment, CreateAttachmentFromBase64. 
- String NotificationTemplateId - ид шаблона уведомления, которое будет отправлено методом SendNotificationAboutError

Поля, необязательные для переопределения (Теги, которые используются для тегирования уведомлений в методе SendNotificationAboutError). *Возможно, этому методу и тегам тут не место, и если будет время, надо бы их вынести куда-то ещё*
 - String NotUpdate_AttrTag = "Not_Updated_Attr" - тег, вместо которого пишутся атрибуты, которые не удалось обновить, и их возможные значение в ECM
 - String CDTS_Info_AttrTag = "CDTS_Info" - тег, вместо которого пишется информация об источнике, необязательный
 - String NodeLink_AttrTag = "Node_Link" - тег, вместо которого пишется ссылка на созданную/обновлённую ноду

- Create(Object prgCtx, Assoc attrValues, string pName) - создаёт workspace, attrValues - атрибуты и значения.

- Update( Object prgCtx, Dynamic bwNode, Assoc attrValues) - обновляет workspace, 
    - bwNode - обновляемая нода или ид обновляемой ноды, 
    - attrValues - атрибуты и значения, которые нужно обновить.

- CreateAttachment( Object prgCtx, Dynamic bwNodeId, String fileName, Bytes data ) - метод, который создаёт attachment внутри папки "AttachmentFolderName" workspace.
    - bwNodeId - нода или ид ноды, в которой создаётся attachment.
    - fileName - наименование файла
    - data - контент файла в байтах
- CreateAttachmentFromBase64( Object prgCtx, Dynamic bwNodeId, String fileName, String base64)
    - bwNodeId - нода или ид ноды, в которой создаётся attachment.
    - fileName - наименование файла
    - base64 - контент файла в виде base64
- AddDocVersionFromBytes( Object prgCtx, Dynamic node, String fileName, Bytes data) -метод для обновления контента файла, добавляет версию документа.
    - node - нода-attachment, у которой обновляется версия документа
    - fileName - наименование файла
    - data - контент файла в байтах
- AddDocVersionFromBase64( Object prgCtx, Dynamic node, String fileName, String base64)-метод для обновления контента файла, добавляет версию документа.
    - node - нода-attachment, у которой обновляется версия документа
    - fileName - наименование файла
    - data - контент файла в байтах

- SendNotificationAboutError( Object prgCtx, List notUpateAttrs, List recipients, Assoc nodeData, Dynamic cdtsInfo) - метод, отправляет уведомление с описанием необновлённых атрибутов в результате создания или обновления workspace. Шаблон уведомления должен быть задав в поле NotificationTemplateId.
    - notUpateAttrs - список необновлённых атрибутов, у каждого элемента списка должны быть "PossibleValues" - возможные значения атрибута в ECM (иначе в уведомлении будет "no values"),
    "DisplayName" - наименование атрибута, "Value" - значение, которое пришло из CDTS (не было проставлено по причине отсутствия в списке возможных. По этим данным формируется значение тега "Not_Updated_Attr".
    - recipients - список email, на которые будет отправлено уведомление
    - nodeData - данные ноды ссылка на которую заменит тег "Node_Link". Объект должен содержать поля "Id", "Name".
    - cdtsInfo - информация об источнике (например, документ из CDTS), строчка, данными которой заменяется тег "CDTS_Info" 

## **Сервисы-наследники:**
### SalesInvoiceService
Сервис-объект для работы с invice-ами. К созданным инвойсам прикладывается файл, полученный из CDTS счёт.
- GetAttrValuesByCdtsData( Assoc cdtsInvoice, String tenant ) - формирует attrValues для создания workspace "SalesInvoice", использует для этого данные, полученные из CDTS
- GenerateNameByCdtsData( Assoc invoiceData, String tenant ) - генерит наименование ноды, используя данные из CDTS.
- GetCdtsInfo( Assoc invoiceData, String tenant ) - генерит строчку с информацией о документе из CDTS для уведомлений (уведомления в случае, если какие-то атрибуты не проставлены из-а несоответствия значений в словарях ECM и CDTS)

### AcceptanceActService
Сервис-объект для работы с act-ами. К созданным актам никаких файлов не прикладывается, но у актов есть несколько атрибутов, которые автоматически проставляются по значениям, полученным из CDTS, и они могут быть созданы в разных категориях, в зависимости от значения поля "продукт".

String ActType_AttrName = "Product/Service" - наименование атрибута, в зависимости от которого выбиается шаблон и категория создаваемого workspace.

- GetAttrValuesByCdtsData( Object prgCtx, Assoc cdtsAct ) - формирует attrValues для создания workspace "DAA...", использует для этого данные, полученные из CDTS
- GenerateNameByCdtsData( Assoc actData) - генерит наименование ноды, используя данные из CDTS.
- GetCdtsInfo( Assoc actData ) - генерит строчку с информацией о документе из CDTS для уведомлений (уведомления в случае, если какие-то атрибуты не проставлены из-а несоответствия значений в словарях ECM и CDTS)

- GetContractorData( Object prgCtx, String cdtsVal ) - получает из БД ECM дополнительные данные контракта:
    - contractNumber - номер контракта в ECM (это не число и не порядковый номер, это наименование, поэтому значение не равно значению, полученному из CDTS),
    - дата контракта
    - ИД контракта в ERM. 
    Входные параметры метода - cdtsVal - номер контракта, полученный из CDTS.

- GetContractorDetails( Object prgCtx, String contractorId, String contractorNameEng ) - метод получает данные, которыми должны заполнится атрибуты (зависят от выбранного контракта) из таблицы "KPO_Marketing_AOA_Contractor":
    - adresse
    - contractorNameRus
    - buyerNameEng
    - buyerNameRus
    Входные параметры метода: contractorNameEng - получено из CDTS, contractorId - ид контракта в ECM.

- GetDecadeValue( Integer val ) - возвращает значение декады в ECM, соответствующее значению декады в CDTS.

- GetDeliveryMonth( Object prgCtx, Integer val ) - возвращает наименования месяца (английское и русское) по значению, которое пришло из CDTS (это номер месяца, от 1 до 12).

