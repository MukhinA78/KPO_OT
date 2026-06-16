import { Component, ViewChild, AfterViewInit } from "@angular/core";
import { NgStyle, NgClass, CommonModule } from "@angular/common";
import { FormControl, FormsModule, ReactiveFormsModule } from "@angular/forms";

import { MatSlideToggleModule } from "@angular/material/slide-toggle";
import { MatToolbarModule } from "@angular/material/toolbar";
import {
  MAT_FORM_FIELD_DEFAULT_OPTIONS,
  MatFormFieldModule,
} from "@angular/material/form-field";
import { MatInputModule } from "@angular/material/input";
import { MatIconModule } from "@angular/material/icon";
import { MatButtonModule } from "@angular/material/button";
import { SelectionModel } from "@angular/cdk/collections";
import { MatSelectModule } from "@angular/material/select";
import { MatMenuModule } from "@angular/material/menu";
import { MatTooltipModule } from "@angular/material/tooltip";

import { MatPaginator, MatPaginatorModule } from "@angular/material/paginator";
import { MatTableDataSource, MatTableModule } from "@angular/material/table";
import { MatDialog } from "@angular/material/dialog";

import { WindowService } from "./services/windowService";
import { ControllerService } from "./services/controllerService";
import { ModalMeessageService } from "./services/modalMeessageService";
import { ModifyDictionaryRecordComponent } from "./components/modify-dictionary-record/modify-dictionary-record.component";
import { ModifyRecordPermissionComponent } from "./components/modify-record-permission/modify-record-permission.component";
import { ModifyDictionaryComponent } from "./components/modify-dictionary/modify-dictionary.component";
import { ModifyDictionaryCascadeStructureComponent } from "./components/modify-dictionary-cascade-structure/modify-dictionary-cascade-structure.component";
import { FileUploadDialogComponent } from "./components/file-upload-dialog/file-upload-dialog.component";

import moment from "moment";
declare var $: any;

@Component({
  selector: "app-root",
  imports: [
    ModifyDictionaryRecordComponent,
    CommonModule,
    MatMenuModule,
    FormsModule,
    ReactiveFormsModule,
    MatFormFieldModule,
    MatSelectModule,
    MatInputModule,
    NgStyle,
    NgClass,
    MatSlideToggleModule,
    MatToolbarModule,
    MatButtonModule,
    MatIconModule,
    MatTableModule,
    MatPaginatorModule,
    ModifyRecordPermissionComponent,
    ModifyDictionaryComponent,
    ModifyDictionaryCascadeStructureComponent,
    MatTooltipModule,
  ],
  providers: [
    {
      provide: MAT_FORM_FIELD_DEFAULT_OPTIONS,
      useValue: { subscriptSizing: "dynamic" },
    },
  ],
  templateUrl: "./app.component.html",
  styleUrl: "./app.component.css",
})
export class AppComponent implements AfterViewInit {
  nameFilter = new FormControl("");
  displayedDicrionariesColumns: string[] = ["icon", "dysplay_name"];
  selectedDictionaryColumns: any[] = [];
  selectedfiltersData: any[] = [];
  selectedDictionaryDisplayedColumns: any[] = [];
  dataSource: any;
  dictionariesFilterValue: any;
  selectedDataSource: any;
  locale: string = "_en_US";
  isAdmin: boolean = false;
  locales: any = [this.locale];
  selectedDictionaryRecord: any; // Текущая, выбранная запись в выбранном справочнике.
  selectedDictionary: Dictionary; // Текущий выбранный справочник.
  selectedColumnsDefinition: any; // Данные столбцов выбранного справочника
  selectedPk: any; // Primary key таблицы выбранного справочника
  selection = new SelectionModel<Dictionary>(false, []);
  dictionarySelection = new SelectionModel<any>(false, []);
  page: number = 0;
  limitOnPageRight: number = 20;
  limitOnPageLeft: number = 20;
  totalCount: number = 0;
  positionFilter: any;
  filters: any = {};

  editRecordWindow: any;

  @ViewChild("rightPaginator", { static: true }) rightPaginator: MatPaginator;
  @ViewChild("leftPaginator") leftPaginator: MatPaginator;
  @ViewChild("modifyDictionaryRecordDialog")
  modifyDictionaryRecordDialog: ModifyDictionaryRecordComponent;
  @ViewChild("modifyRecordPermissionDialog")
  modifyRecordPermissionDialog: ModifyRecordPermissionComponent;
  @ViewChild("modifyDictionaryComponent")
  modifyDictionaryDialog: ModifyDictionaryComponent;
  @ViewChild("modifyDictionaryCascadeStructureComponent")
  modifyDictionaryCascadeStructureDialog: ModifyDictionaryCascadeStructureComponent;

  constructor(
    public dialog: MatDialog,
    public windowService: WindowService,
    public controllerService: ControllerService,
    public modalMeessageService: ModalMeessageService,
  ) {}

  convertDate(eventValue: any) {

    if (eventValue) {

      return moment(eventValue).format("DD.MM.YYYY");
    } else {

      return "";
    }
  }

  createNewDictionary() {

    this.modifyDictionaryDialog.open("Create New Dictionary", "new");
  }

  clearDictionariesFilter() {

    this.dictionariesFilterValue = null;
    this.dataSource.filter = this.dictionariesFilterValue;
  }

  importDictionary() {
    const dialogRef = this.dialog.open(FileUploadDialogComponent, {
      width: "600px", // Adjust as needed
      data: { title: "Select file for import." },
    });

    dialogRef.afterClosed().subscribe((result) => {
      var isFile = typeof result.name == "string";
      if (isFile) {
        this.modalMeessageService.process();
        this.controllerService
          .importDictionary(result)
          .then((res: any) => {
            if (res.ok) {
              this.modalMeessageService.close();
              this.modalMeessageService.info(
                "Dictionary successfully imported.",
              );
            } else {
              throw new Error(res.errMsg);
            }
          })
          .catch((err: any) => {
            this.modalMeessageService.close();
            this.modalMeessageService.error(err.message);
          });
      }
      dialogRef.close();
    });
  }

  exportToFile() {

    return this.controllerService
      .exportDictionary(this.selectedDictionary)
      .then((res: any) => {});
  }

  addRecordsFromXlsx() {

    var that = this;
    const dialogRef = this.dialog.open(FileUploadDialogComponent, {
      width: "600px", // Adjust as needed
      data: { title: "Select file for import data." },
    });

    dialogRef.afterClosed().subscribe((result) => {

      var isFile = typeof result.name == "string";
      if (isFile) {
        
        this.modalMeessageService.process();
        this.controllerService
          .importDictionaryData(result, that.selectedDictionary)
          .then((res: any) => {
            if (res.ok) {
              this.modalMeessageService.close();
              this.modalMeessageService.info(
                "Dictionary data successfully imported.",
              );
            } else {
              throw new Error(res.errMsg);
            }
          })
          .catch((err: any) => {

            this.modalMeessageService.close();
            this.modalMeessageService.error(err.message);
          });
      }
      dialogRef.close();
    });
    console.log( this.selectedDictionary)
  }

  modifyDictionary() {
    this.modifyDictionaryDialog.open("Edit dictionary", "modify");
  }

  modifyCascadeDictionaryStructure() {
    this.modifyDictionaryCascadeStructureDialog.open(
      "Edit Cascade Structure for Dictionary:",
    );
  }

  deleteDictionary() {
    if (!this.selectedDictionary || !this.selectedDictionary.id) {
      this.modalMeessageService.info("Dictionary isn't selected.");
      return;
    }

    this.modalMeessageService
      .confirm("Are You Sure? Selectet Dictionary will be deleted.")
      .then((ok) => {
        if (ok) {
          this.modalMeessageService.process();
          return this.controllerService
            .deleteDictionaryStructure(
              this.selectedDictionary.id,
              this.selectedDictionary.table_name,
            )
            .then((res: any) => {
              if (!res.ok) {
                throw new Error(res.errMsg);
              }
              this.modalMeessageService.close();
              this.modalMeessageService
                .info("Dictionary successfully deleted.")
                .then(() => {
                  location.reload();
                });
            })
            .catch((err: any) => {
              this.modalMeessageService.close();
              this.modalMeessageService.error(err);
            });
        }
      });
  }

  /**
   * Экспортировать выбраный справочник в XLSX.
   */
  exportToXlsx(): any {
    if (!this.selectedDictionary || !this.selectedDictionary.id) {
      this.modalMeessageService.info("Dictionary isn't selected.");
      return;
    }

    this.modalMeessageService
      .confirm("Export directory data to XLSX?")
      .then((ok) => {
        if (ok) {
          let filtersList = Object.values(this.filters);

          this.modalMeessageService.process();
          return this.controllerService
            .exportToXlsx(
              this.selectedDictionary.id,
              this.selectedDictionary.table_name,
              filtersList,
            )
            .then((res: any) => {
              if (!res.ok) {
                throw new Error(res.errMsg);
              }
              this.modalMeessageService.close();
              this.modalMeessageService
                .info(
                  "Data export has started. Once the process is complete, you will receive a notification with a download link.",
                )
                .then(() => {
                  //location.reload();
                });
            })
            .catch((err: any) => {
              this.modalMeessageService.close();
              this.modalMeessageService.error(err);
            });
        }
      });
  }

  /**
   * Добавить запись к текущему справочнику.
   */
  addNewRecord() {
    return this.modifyDictionaryRecordDialog
      .open("Add new record: ", "new")
      .then(() => {
        if (this.modifyDictionaryRecordDialog.dataChanged) {
          return this.selectDictionary().then(() => {
            this.modalMeessageService.info("Record successfully added.");
          });
        }
      });
  }

  editRowPermission() {
    if (this.selectedDictionaryRecord) {
      this.editRecordPermission(this.selectedDictionaryRecord);
    } else {
      this.modalMeessageService.error("No directory entry selected.");
      return;
    }
  }

  editRecord() {
    if (this.selectedDictionaryRecord) {
      return this.modifyDictionaryRecordDialog
        .open("Edit record: ", "modify")
        .then(() => {
          if (this.modifyDictionaryRecordDialog.dataChanged) {
            return this.selectDictionary().then(() => {
              this.modalMeessageService.info("Record successfully updated.");
            });
          }
        });
    } else {
      this.modalMeessageService.error("No directory entry selected.");
      return null;
    }
  }

  deleteRecord() {
    if (this.selectedDictionaryRecord) {
      this.modalMeessageService
        .confirm("Delete Record? Are You Sure?")
        .then((res: any) => {
          if (res) {
            this.modalMeessageService.process();
            return this.controllerService
              .deleteRecord(
                this.selectedDictionaryRecord[this.selectedPk],
                this.selectedPk,
                this.selectedDictionary.table_name,
              )
              .then((res: any) => {
                this.modalMeessageService.close();
                return this.selectDictionary().then(() => {
                  this.modalMeessageService.info(
                    "Record successfully deleted.",
                  );
                });
              })
              .catch((err: any) => {
                this.modalMeessageService.close();
                this.modalMeessageService.error(err);
              });
          }
        });
    } else {
      this.modalMeessageService.error("No directory entry selected.");
    }
  }

  applyFilter(event: any) {
    this.dataSource.filter = event.target.value.trim().toLowerCase();
  }

  clearFilter(key: any, column: any) {
    column.fVal = null;
    $("#" + key).val("");
    delete this.filters[key];

    this.filtersApply();
  }

  filterchanged(event: any, column: any) {
    let key;
    if (column.dataIndex.includes("ReferenceTableFieldPrefix")) {
      key = `${column.dataIndex}`;
    } else {
      key = `ReferenceTableFieldPrefix_${this.selectedDictionary.id}_${column.dataIndex}`;
    }

    this.filters[key] = { xtype: "text", name: key, value: event.target.value };
  }

  filtersApply() {
    this.selectDictionary();
  }

  dictionaryHandlePageEvent(event: any) {
    this.limitOnPageRight = event.pageSize;
    if (event.pageIndex == 0) {
      this.page = 0;
    } else if (
      Math.round(event.length / event.pageSize) == event.pageIndex ||
      Math.round(event.length / event.pageSize) - 1 == event.pageIndex
    ) {
      this.page = event.pageIndex;
    } else {
      //this.page = event.pageIndex * event.pageSize;
      this.page =
        event.previousPageIndex < event.pageIndex
          ? this.page + 1
          : this.page - 1;
    }

    this.selectDictionary();
  }

  /**
   * Выбрать запись справочника в выбранном справочнике
   */
  selectRecordOfDictionary(): any {
    this.selectedDictionaryRecord = this.dictionarySelection.selected[0];
  }

  selectDictionary(): any {
    if (!this.selection.selected || !this.selection.selected[0]) {
      return Promise.resolve(true);
    }

    this.selectedDictionaryRecord = null;
    this.modalMeessageService.process();
    this.selectedDictionary = this.selection.selected[0];
    let filtersList = Object.values(this.filters);
    return Promise.all([
      this.controllerService.getDictionaryData(
        this.selectedDictionary.id,
        this.page + 1,
        this.limitOnPageRight,
        filtersList,
      ),
      this.controllerService.getDictionaryColumns(this.selectedDictionary.id),
    ])
      .then(([dictionaryData, columnsData]) => {
        if (!columnsData.ok) {
          throw new Error(columnsData.errMsg);
        }

        this.selectedColumnsDefinition = columnsData.data;

        if (this.totalCount !== dictionaryData.data.totalCount) {
          this.totalCount = dictionaryData.data.totalCount;
          this.page = 0;
        }

        this.selectedDataSource.data = dictionaryData.data.DicrionaryGridData;
        this.selectedDictionaryColumns = dictionaryData.data.columnData;

        this.selectedfiltersData = dictionaryData.data.filtersData;
        this.selectedPk = dictionaryData.data.currentPrimaryKey;
        for (let c of this.selectedDictionaryColumns) {
          c["filtrable"] = false;
          for (let f of this.selectedfiltersData) {
            if (f.text == c.text) {
              c.filtrable = true;
            }
          }
        }
        this.selectedDictionaryDisplayedColumns =
          this.selectedDictionaryColumns.map((col: any) => col.dataIndex); //["Attr_RecordID", "Attr_RemarksGroupNum", "Attr_RemarksGroupDescription"]
        if (this.isAdmin) {
          this.selectedDictionaryDisplayedColumns.push("permissions");
        }
        this.modalMeessageService.close();
      })
      .catch((err) => {
        this.modalMeessageService.close();
        this.modalMeessageService.error(err);
      });
  }

  clearAllFiltersAndSelectDictionary() {
    this.filters = {};
    this.selectDictionary();
  }

  editRecordPermission(row: any) {
    setTimeout(() => {
      return this.modifyRecordPermissionDialog.open("Modify record permission");
    }, 200);
  }

  ngAfterViewInit(): void {
    this.modalMeessageService.process();
    Promise.all([
      this.controllerService.getDictionaries(),
      this.controllerService.getInitialData(),
    ])
      .then(([dictionariesData, initialData]) => {
        if (!dictionariesData.ok) {
          throw new Error(
            dictionariesData.errMsg || "Problem with connection to server.",
          );
        }
        if (!initialData.ok) {
          throw new Error(
            initialData.errMsg || "Problem with connection to server.",
          );
        }

        this.locale = initialData.data.locale;
        this.isAdmin = initialData.data.isAdmin;
        this.locales = initialData.data.locales;
        this.modalMeessageService.close();
        this.dataSource = new MatTableDataSource<Dictionary>(
          this.prepareData(dictionariesData.data),
        );
        this.dataSource.paginator = this.leftPaginator;
        this.selectedDataSource = new MatTableDataSource<any>();
        this.selectedDataSource.paginator = this.rightPaginator;

        this.dataSource.filterPredicate = (
          data: any,
          filter: string,
        ): boolean => {
          return data.dysplay_name.toLowerCase().includes(filter.toLowerCase());
        };
      })
      .catch((err) => {
        this.modalMeessageService.close();
        this.modalMeessageService.error(err);
      })
      .finally(() => {
        this.init();
      });

    this.getClipboardText().then(function (res: any) {
      try {
        let obj = JSON.parse(res);
        if (obj["dictionaryLeftPanelWidth"]) {
          $("#panel-left").width(obj["dictionaryLeftPanelWidth"]);
        }
      } catch (ex) {}
    });
  }

  async getClipboardText(): Promise<string | null> {
    try {
      return await navigator.clipboard.readText();
    } catch (error) {
      return null;
    }
  }

  toString(obj: any) {
    return JSON.stringify(obj);
  }

  prepareData(raw: any[]) {
    let res: Dictionary[] = [];
    raw.forEach((row) => {
      res.push({
        id: row.ID,
        dysplay_name: row["DisplayName_" + this.locale],
        table_name: row.TableName,
        type: row.DictType,
        description: row["Description_" + this.locale],
        isEditable: row.IsEditable,
        isModifayable: row.IsModifayable,
      });
    });
    return res;
  }

  init() {
    var selector = $("#splitter-center");
    $("#panel-left").resizable({
      handles: "e",
      handleSelector: selector,
      resizeHeight: false,
      resizeWidth: true,
      aspectRatio: true,
      onDragEnd: function (e: any, el: any, opt: any) {
        let leftPanelWidth: any = el.width();
        let lopObj = { dictionaryLeftPanelWidth: leftPanelWidth };
        navigator.clipboard.writeText(JSON.stringify(lopObj));
      }
    });
  }
}

export interface Dictionary {
  id: number;
  dysplay_name: string;
  table_name: string;
  description: string;
  type: number;
  isEditable: number;
  isModifayable: number;
}

export interface Filter {
  xtype: number;
  name: string;
  value: string;
}
