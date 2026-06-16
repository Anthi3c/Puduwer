<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\EntrenadorController;
use App\Http\Controllers\AlumnoController;
use App\Http\Controllers\RendimientoAlumnoController;
use App\Http\Controllers\AuthController;

// Rutas públicas de autenticación
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login',    [AuthController::class, 'login']);

// Rutas protegidas con Sanctum
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me',      [AuthController::class, 'me']);

    Route::apiResource('entrenadores',      EntrenadorController::class);
    Route::apiResource('alumnos',           AlumnoController::class);
    Route::apiResource('rendimiento-alumno', RendimientoAlumnoController::class);
});
