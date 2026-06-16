import { Component, Inject } from '@angular/core';
import { CommonModule } from '@angular/common';  
import { MatDialogRef, MAT_DIALOG_DATA } from '@angular/material/dialog';
import { MatIconModule } from '@angular/material/icon';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatButtonModule } from '@angular/material/button';
import {
  MatDialogModule,
  MAT_DIALOG_DEFAULT_OPTIONS
} from '@angular/material/dialog';


@Component({
  selector: 'app-alert-dialog',
  imports: [MatIconModule, MatProgressSpinnerModule, MatDialogModule, MatButtonModule, CommonModule],
  templateUrl: './alert-dialog.component.html'
})
export class AlertDialog {
  message: string = 'An unspecified error has occurred';
  icon: string = '';
  okText = 'Ok';
  cancelText = 'Cancel';

  constructor(
    @Inject(MAT_DIALOG_DATA)
    private data: {
      message: string;
      icon: any;
      buttonText: string;
    },
    private dialogRef: MatDialogRef<AlertDialog>
  ) {
    
    if (data?.icon) this.icon = data.icon;
    if (data?.message) this.message = data.message;
    if (data?.buttonText) this.okText = data.buttonText;
  }

  ok() {
  
    this.closeDialog(true);
  }

  cancel() {

    this.closeDialog(false);
  }
  
  closeDialog(res:boolean) {
    
    this.dialogRef.close(res);
  }
}
