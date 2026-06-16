<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\Alumno;
use App\Models\Entrenador;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class AuthController extends Controller
{
    private function verificarTokenFirebase(string $idToken): ?array
    {
        try {
            $response = Http::post(
                "https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=" . env('FIREBASE_API_KEY'),
                ['idToken' => $idToken]
            );

            if ($response->failed()) {
                \Log::error('Firebase verification failed', ['status' => $response->status(), 'body' => $response->body()]);
                return null;
            }

            $users = $response->json('users');

            if (empty($users)) {
                \Log::error('No users found in Firebase response');
                return null;
            }

            return $users[0];
        } catch (\Exception $e) {
            \Log::error('Firebase verification exception', ['message' => $e->getMessage()]);
            return null;
        }
    }

    public function register(Request $request)
    {
        $request->validate([
            'firebase_uid' => 'required|string',
            'rut'          => 'required|string|max:12|unique:usuarios,rut',
            'nombre'       => 'required|string|max:100',
            'email'        => 'required|email|unique:usuarios,email',
            'tipo_usuario' => 'required|in:alumno,entrenador',
            'edad'         => 'required_if:tipo_usuario,alumno|integer|min:1',
        ]);

        $usuario = User::create([
            'rut'          => $request->rut,
            'nombre'       => $request->nombre,
            'email'        => $request->email,
            'firebase_uid' => $request->firebase_uid,
            'tipo_usuario' => $request->tipo_usuario,
        ]);

        if ($request->tipo_usuario === 'alumno') {
            Alumno::create([
                'rut'          => $request->rut,
                'nombre'       => $request->nombre,
                'edad'         => $request->edad,
                'tipo_usuario' => 'alumno',
            ]);
        } else {
            Entrenador::create([
                'rut'           => $request->rut,
                'nombre'        => $request->nombre,
                'lista_alumnos' => [],
                'tipo_usuario'  => 'entrenador',
            ]);
        }

        return response()->json([
            'mensaje'  => 'Usuario registrado exitosamente',
            'usuario'  => $usuario,
        ], 201);
    }

    public function login(Request $request)
    {
        $request->validate([
            'firebase_uid' => 'required|string',
        ]);

        $usuario = User::where('firebase_uid', $request->firebase_uid)->first();

        if (!$usuario) {
            return response()->json([
                'mensaje' => 'Usuario no encontrado, regístrate primero'
            ], 404);
        }

        return response()->json([
            'mensaje' => 'Login exitoso',
            'usuario' => $usuario,
        ], 200);
    }
}