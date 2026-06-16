import { bootstrapApplication } from '@angular/platform-browser';
import { appConfig } from './app/app.config';
import { AppComponent } from './app/app.component';
import { provideHttpClient } from "@angular/common/http";

// const appRoot = document.createElement( 'app-root' ); 
// document.body.appendChild(appRoot);

setTimeout(() => {
  bootstrapApplication(AppComponent,  {
  providers: [
    //importProvidersFrom(AppRoutingModule),
    provideHttpClient()
  ]
})
.catch((err) => console.error(err));
});

