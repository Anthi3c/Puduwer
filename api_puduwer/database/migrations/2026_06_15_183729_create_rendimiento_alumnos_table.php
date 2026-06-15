<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('rendimiento_alumno', function (Blueprint $table) {
            $table->id();
            $table->string('rut_alumno', 12);
            $table->date('fecha_ultima_revision')->nullable();
            $table->decimal('velocidad', 5, 2)->nullable();
            $table->decimal('altura', 5, 2)->nullable();
            $table->decimal('peso', 5, 2)->nullable();
            $table->decimal('resistencia', 5, 2)->nullable();
            $table->text('anotaciones')->nullable();
            $table->timestamps();

            //Llave foránea
            $table->foreign('rut_alumno')
                ->references('rut')
                ->on('alumnos')
                ->onDelete('cascade');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('rendimiento_alumnos');
    }
};
