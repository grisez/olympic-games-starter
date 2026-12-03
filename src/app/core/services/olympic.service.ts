import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable, of } from 'rxjs';
import { catchError } from 'rxjs/operators';
import { Olympic } from '../models/Olympic';

@Injectable({
  providedIn: 'root',
})
export class OlympicService {
  private olympicUrl = './assets/mock/olympic.json';

  constructor(private http: HttpClient) {}

  getOlympics(): Observable<Array<Olympic>> {
    return this.http.get<Array<Olympic>>(this.olympicUrl).pipe(
      // Returning the caught observable would send the request again, endlessly, and the page would never load
      catchError((error) => {
        console.error(error);
        return of([]);
      })
    );
  }
}
