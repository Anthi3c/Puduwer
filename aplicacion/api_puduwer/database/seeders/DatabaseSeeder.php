<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Alumno;
use App\Models\Entrenador;
use App\Models\RendimientoAlumno;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // ── Entrenador ──────────────────────────────────────────
        Entrenador::create([
            'rut'          => '11111111-1',
            'nombre'       => 'Carlos Entrenador',
            'tipo_usuario' => 'entrenador',
            'lista_alumnos'=> ['12345678-9', '17632849-K', '17657549-0'],
        ]);

        User::create([
            'name'         => 'Carlos Entrenador',
            'email'        => 'entrenador@puduwer.com',
            'password'     => Hash::make('password'),
            'tipo_usuario' => 'entrenador',
        ]);

        // ── Alumnos ─────────────────────────────────────────────
        $alumnos = [
            ['rut' => '12345678-9', 'nombre' => 'Florencia Flores',    'edad' => 20],
            ['rut' => '17632849-K', 'nombre' => 'Armando Casas Rojas', 'edad' => 23],
            ['rut' => '17657549-0', 'nombre' => 'Elvis Teck',          'edad' => 15],
        ];

        foreach ($alumnos as $data) {
            Alumno::create([
                'rut'          => $data['rut'],
                'nombre'       => $data['nombre'],
                'edad'         => $data['edad'],
                'tipo_usuario' => 'alumno',
            ]);

            User::create([
                'name'         => $data['nombre'],
                'email'        => strtolower(explode(' ', $data['nombre'])[0]) . '@puduwer.com',
                'password'     => Hash::make('password'),
                'tipo_usuario' => 'alumno',
            ]);

            RendimientoAlumno::create([
                'rut_alumno'           => $data['rut'],
                'velocidad'            => rand(8, 15) + (rand(0, 9) / 10),
                'altura'               => rand(155, 185),
                'peso'                 => rand(55, 90),
                'resistencia'          => rand(20, 60),
                'anotaciones'          => 'Datos iniciales del alumno.',
                'fecha_ultima_revision'=> now()->toDateString(),
            ]);
        }
    }
}
