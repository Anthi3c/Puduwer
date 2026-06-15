<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Entrenador;

class EntrenadorController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $entrenadores=Entrenador::all();
        return response()->json($entrenadores, 200);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'rut' => 'required|string|max:12|unique:entrenadores',
            'nombre' => 'required|string|max:100',
            'lista_alumnos' => 'nullable|array',
            'tipo_usuario' => 'nullable|string|max:20',
        ]);

        $entrenador = Entrenador::create($request->all());
        return response()->json($entrenador, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show($rut)
    {
        $entrenador = Entrenador::find($rut);

        if (!$entrenador) {
            return response()->json(['mensaje' => 'No se encontró al entrenador'], 404);
        }

        return response()->json($entrenador, 200);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $rut)
    {
        $entrenador = Entrenador::find($rut);

        if (!$entrenador) {
            return response()->json(['mensaje' => 'No se encontró al entrenador'], 404);
        }

        $request->validate([
            'nombre' => 'nullable|string|max:100',
            'lista_alumnos' => 'nullable|array',
            'tipo_usuario' => 'nullable|string|max:20',
        ]);

        $entrenador->update($request->all());
        return response()->json($entrenador, 200);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy($rut)
    {
        $entrenador = Entrenador::find($rut);

        if (!$entrenador) {
            return response()->json(['mensaje' => 'No se encontró al entrenador'], 404);
        }

        $entrenador->delete();
        return response()->json(['mensaje' => 'Entrenador eliminado'], 200);
    }
}
