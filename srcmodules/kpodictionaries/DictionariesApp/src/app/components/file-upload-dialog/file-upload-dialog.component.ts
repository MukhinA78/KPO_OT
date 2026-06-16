// In the file-upload-dialog.component.ts
import {Component, Inject} from '@angular/core';
import {MatDialogRef, MAT_DIALOG_DATA} from '@angular/material/dialog';
import {MatToolbarModule} from '@angular/material/toolbar';
import {MatButtonModule} from '@angular/material/button';
import {CdkDrag, CdkDragHandle} from '@angular/cdk/drag-drop';

@Component({
  selector: 'app-file-upload-dialog',
  templateUrl: './file-upload-dialog.component.html',
  styleUrls: ['./file-upload-dialog.component.css'],
  imports: [
    MatToolbarModule, MatButtonModule, CdkDrag, CdkDragHandle
  ],
})

export class FileUploadDialogComponent {
  
  selectedFile: File | null = null;
  selectedFileName: any = "";
  title: string = "";

  constructor(public dialogRef: MatDialogRef<FileUploadDialogComponent>,
    @Inject(MAT_DIALOG_DATA) public data: any
  ) {}

  onFileSelected(event: any): void {
    if (event.target.files.length > 0) {
      this.selectedFile = event.target.files[0];
      this.selectedFileName = this.selectedFile?.name;
   }
 }

  // Implement upload logic here using HttpClient
  uploadFile(): void {
    if (this.selectedFile) {
      // Send selectedFile to backend
      // On success, close dialog with a result
      this.dialogRef.close(this.selectedFile);
   }
 }
}