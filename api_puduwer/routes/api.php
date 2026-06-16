<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\EntrenadorController;
use App\Http\Controllers\AlumnoController;
use App\Http\Controllers\RendimientoAlumnoController;
use App\Http\Controllers\AuthController;


Route::apiResource('entrenadores', EntrenadorController::class);

Route::apiResource('alumnos', AlumnoController::class);

Route::apiResource('rendimiento-alumno', RendimientoAlumnoController::class);

Route::post('/register', [AuthController::class, 'register']);

Route::post('/login',    [AuthController::class, 'login']);

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');
