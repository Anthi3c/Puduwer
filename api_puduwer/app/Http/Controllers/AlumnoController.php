<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Alumno;  

class AlumnoController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $alumnos = Alumno::all();
        return response()->json($alumnos, 200);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'rut' => 'required|string|max:12|unique:alumnos',
            'nombre' => 'required|string|max:100',
            'edad' => 'required|integer|min:1',
            'tipo_usuario' => 'nullable|string|max:20',
        ]);

        $alumno = Alumno::create($request->all());
        return response()->json($alumno, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show($rut)
    {
        $alumno = Alumno::with('rendimiento')->find($rut);

        if (!$alumno) {
            return response()->json(['mensaje' => 'Alumno no encontrado'], 404);
        }

        return response()->json($alumno, 200);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $rut)
    {
        $alumno = Alumno::find($rut);

        if (!$alumno) {
            return response()->json(['mensaje' => 'Alumno no encontrado'], 404);
        }

        $request->validate([
            'nombre'       => 'nullable|string|max:100',
            'edad'         => 'nullable|integer|min:1',
            'tipo_usuario' => 'nullable|string|max:20',
        ]);

        $alumno->update($request->all());
        return response()->json($alumno, 200);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy($rut)
    {
        $alumno = Alumno::find($rut);

        if (!$alumno) {
            return response()->json(['mensaje' => 'Alumno no encontrado'], 404);
        }

        $alumno->delete();
        return response()->json(['mensaje' => 'Alumno eliminado correctamente'], 200);
    }
}
