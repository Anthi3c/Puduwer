<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\RendimientoAlumno;

class RendimientoAlumnoController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $rendimiento = RendimientoAlumno::with('alumno')->get();
        return response()->json($rendimiento, 200);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'rut_alumno' => 'required|string|exists:alumnos,rut',
            'fecha_ultima_revision' => 'nullable|date',
            'velocidad' => 'nullable|numeric',
            'altura' => 'nullable|numeric',
            'peso' => 'nullable|numeric',
            'resistencia' => 'nullable|numeric',
            'anotaciones' => 'nullable|string',
        ]);

        $rendimiento = RendimeintoAlumno::create($request->all());
        return response()->json($rendimiento, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show($id)
    {
        $rendimiento = RendimientoAlumno::with('alumno')->find($id);

        if (!$rendimiento) {
            return response()->json(['mensaje' => 'Alumno sin registro de Rendimiento'], 404);
        }

        return response()->json($rendimiento, 200);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $id)
    {
        $rendimiento = RendimientoAlumno::find($id);

        if (!$rendimiento) {
            return response()->json(['mensaje' => 'Alumno sin registro de Rendimiento'], 404);
        }

        $request->validate([
            'fecha_ultima_revision' => 'nullable|date',
            'velocidad' => 'nullable|numeric',
            'altura' => 'nullable|numeric',
            'peso' => 'nullable|numeric',
            'resistencia' => 'nullable|numeric',
            'anotaciones' => 'nullable|string',
        ]);

        $rendimiento->update($request->all());
        return response()->json($rendimiento, 200);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy($id)
    {
        $rendimiento = RendimientoAlumno::find($id);

        if (!$rendimiento) {
            return response()->json(['mensaje' => 'Alumno sin registro de Rendimiento'], 404);
        }

        $rendimiento->delete();
        return response()->json(['mensaje' => 'Registros del alumno eliminado correctamente'], 200);
    }
}
