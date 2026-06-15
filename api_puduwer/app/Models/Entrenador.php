<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Entrenador extends Model
{
    protected $table = 'entrenadores';
    protected $primaryKey = 'rut';
    public $incrementing = false;
    protected $keyType = 'string';

    protected $fillable = [
        'rut', 
        'nombre', 
        'lista_alumnos', 
        'tipo_usuario'
    ];

    protected $casts = [
        'lista_alumnos' => 'array'
    ];
}
