<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Alumno extends Model
{
    protected $table = 'alumnos';
    protected $primaryKey = 'rut';
    public $incrementing = false;
    protected $keyType = 'string';

    protected $fillable = [
        'rut', 
        'nombre', 
        'edad', 
        'tipo_usuario'
    ];

    public function rendimiento()
    {
        return $this->hasMany(RendimientoAlumno::class, 'rut_alumno', 'rut');
    }
}
