<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class RendimientoAlumno extends Model
{
    protected $table = 'rendimiento_alumno';

    protected $fillable = [
        'rut_alumno',
        'fecha_ultima_revision',
        'velocidad', 
        'altura', 
        'peso',
        'resistencia', 
        'anotaciones'
    ];

    public function alumno()
    {
        return $this->belongsTo(Alumno::class, 'rut_alumno', 'rut');
    }
}
