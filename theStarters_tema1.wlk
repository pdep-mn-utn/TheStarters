// ---------------------------------------------------------------------
// Punto 1: ¡Está evolucionando!
// ---------------------------------------------------------------------

class Pokemon {
  const property apodo
  var especie
  var nivel = 1
  var salvaje = true                                      

  method especie() = especie
  method nivel() = nivel

  method nivelMaximo() = 100

  method subirDeNivel() {
    self.validarNivelMaximo()
    nivel += 1
    especie.subioDeNivel(self)
  }

  method validarNivelMaximo() {
    if (nivel == self.nivelMaximo())
      throw new DomainException(message = apodo + " ya está en el nivel máximo")
  }

  method evolucionarA(nuevaEspecie) { especie = nuevaEspecie }

  method esSalvaje() = salvaje                             
  method serCapturado() { salvaje = false }                 
  method puedeEvolucionar() = especie.puedeEvolucionar()    

  method recibirPiedraTrueno() { especie.recibirPiedraTrueno(self) }  
}

class Especie {                                   
  method subioDeNivel(pokemon)                     
  method puedeEvolucionar()                        

  method recibirPiedraTrueno(pokemon) {
    throw new DomainException(message = pokemon.apodo() + " no evoluciona con Piedra Trueno")
  }
}

class EspecieFinal inherits Especie {
  override method subioDeNivel(pokemon) { }
  override method puedeEvolucionar() = false       
}

class EspecieQueEvoluciona inherits Especie {      
  const evolucion
  override method puedeEvolucionar() = true        
}

class EspecieQueEvolucionaPorNivel inherits EspecieQueEvoluciona {
  const nivelDeEvolucion

  override method subioDeNivel(pokemon) {
    if (pokemon.nivel() == nivelDeEvolucion) pokemon.evolucionarA(evolucion)
  }
}


class EspecieQueEvolucionaConPiedra inherits EspecieQueEvoluciona {
  override method subioDeNivel(pokemon) { }
  override method recibirPiedraTrueno(pokemon) { pokemon.evolucionarA(evolucion) }
}

// Familia elegida: Charmander
object charmander inherits EspecieQueEvolucionaPorNivel(evolucion = charmeleon, nivelDeEvolucion = 16) {}
object charmeleon inherits EspecieQueEvolucionaPorNivel(evolucion = charizard,  nivelDeEvolucion = 36) {}
object charizard  inherits EspecieFinal {}

// Mi starter (nivel 5); desde el punto 2 ya no es salvaje: está en el equipo de matias
object chispa inherits Pokemon(apodo = "Chispa", especie = charmander, nivel = 5, salvaje = false) {}

// ---------------------------------------------------------------------
// Punto 2: ¡Pokébola, ve! 
// ---------------------------------------------------------------------

class Pokebola {                                    
  method captura(pokemon) = pokemon.esSalvaje() && self.condicionDeCaptura(pokemon)
  method condicionDeCaptura(pokemon)               
}

class PokebolaConNivelMaximo inherits Pokebola {
  const nivelMaximo
  override method condicionDeCaptura(pokemon) = pokemon.nivel() <= nivelMaximo
}

class Pokeball  inherits PokebolaConNivelMaximo(nivelMaximo = 20) {}
class Superball inherits PokebolaConNivelMaximo(nivelMaximo = 40) {}

class Ultraball inherits Pokebola {
  override method condicionDeCaptura(pokemon) = pokemon.puedeEvolucionar()
}

class Masterball inherits Pokebola {
  override method condicionDeCaptura(pokemon) = true
}

class Entrenador {
  const property nombre
  const property mochila = []
  const property equipo = #{}
  const vencidos = #{}                                     
  var property criterioDeMaestria = campeon               

  method capacidadDelEquipo() = 6
  method tieneEquipoCompleto() = equipo.size() == self.capacidadDelEquipo()

  method lanzar(pokebola, pokemon) {
    self.validarQueTiene(pokebola)
    self.validarLugarEnEquipo()
    mochila.remove(pokebola)
    if (pokebola.captura(pokemon)) self.capturar(pokemon)
  }

  method capturar(pokemon) {
    equipo.add(pokemon)
    pokemon.serCapturado()
  }

  method validarQueTiene(pokebola) {
    if (!mochila.contains(pokebola))
      throw new DomainException(message = nombre + " no tiene esa pokébola en la mochila")
  }

  method validarLugarEnEquipo() {
    if (self.tieneEquipoCompleto())
      throw new DomainException(message = nombre + " ya tiene el equipo completo")
  }

  method pokemonMasFuerte() = equipo.max({ pokemon => pokemon.nivel() })
  method nivelDelMasFuerte() = self.pokemonMasFuerte().nivel()

  method desafiar(rival) {
    if (self.nivelDelMasFuerte() >= rival.nivelDelMasFuerte())
      self.ganarContra(rival)
    else
      rival.ganarContra(self)
  }

  method ganarContra(rival) {
    self.pokemonMasFuerte().subirDeNivel()
    vencidos.add(rival)
  }

  method vencio(rival) = vencidos.contains(rival)
  method cantidadDeVencidos() = vencidos.size()            

  method superadoPor(retador) = retador.vencio(self)

  method esMaestroPokemon() = criterioDeMaestria.esMaestro(self)
}

// Yo, entrenador
object matias inherits Entrenador(nombre = "Matías", equipo = #{chispa}, mochila = [new Pokeball(), new Superball(), new Ultraball()]) {}

// ---------------------------------------------------------------------
// Punto 3: ¡Te reto!  
// ---------------------------------------------------------------------

class DesafioCompuesto {
  const desafios = []
  method superadoPor(retador) = desafios.all({ desafio => desafio.superadoPor(retador) })
}

// Gimnasio de Ciudad Plateada: el último entrenador es el líder
object geodude inherits EspecieFinal {}
object onix    inherits EspecieFinal {}

object rocoso   inherits Pokemon(apodo = "Rocoso", especie = geodude, nivel = 10, salvaje = false) {}
object campista inherits Entrenador(nombre = "Campista", equipo = #{rocoso}) {}

object rocky inherits Pokemon(apodo = "Rocky", especie = onix, nivel = 14, salvaje = false) {}
object brock inherits Entrenador(nombre = "Brock", equipo = #{rocky}) {}

object gimnasioPlateada inherits DesafioCompuesto(desafios = [campista, brock]) {}

// La Liga de este parcial: el gimnasio (compuesto) y el campeón Ash (hoja)
object charizardDeAsh inherits Pokemon(apodo = "Charizard de Ash", especie = charizard, nivel = 40, salvaje = false) {}
object ash inherits Entrenador(nombre = "Ash", equipo = #{charizardDeAsh}) {}

object ligaPokemon inherits DesafioCompuesto(desafios = [gimnasioPlateada, ash]) {}

// En consola:
//   9.times({ _ => chispa.subirDeNivel() })  // Chispa pasa de nivel 5 a 14
//   matias.desafiar(campista)                // 14 vs 10: gana; Chispa sube a 15
//   matias.desafiar(brock)                   // 15 vs 14: gana; Chispa sube a 16 y evoluciona
//   gimnasioPlateada.superadoPor(matias)     // true
//   24.times({ _ => chispa.subirDeNivel() }) // de 16 a 40 (evoluciona a charizard en el 36)
//   matias.desafiar(ash)                     // empate 40 a 40: gana quien desafía
//   ligaPokemon.superadoPor(matias)          // true

// ---------------------------------------------------------------------
// Punto 4: ¿Sos un Maestro Pokémon? 
// ---------------------------------------------------------------------

object kanto {
  const gimnasios = [gimnasioPlateada]
  method gimnasiosSuperadosPor(entrenador) = gimnasios.count({ gimnasio => gimnasio.superadoPor(entrenador) })
}

object campeon {
  const liga = ligaPokemon
  method esMaestro(entrenador) = liga.superadoPor(entrenador)
}

object coleccionista {
  const region = kanto
  method minimoDeGimnasios() = 8
  method esMaestro(entrenador) = region.gimnasiosSuperadosPor(entrenador) >= self.minimoDeGimnasios()
}

object callejero {
  method minimoDeVencidos() = 10
  method esMaestro(entrenador) = entrenador.cantidadDeVencidos() > self.minimoDeVencidos()
}

// En consola:
//   matias.criterioDeMaestria(callejero)     // cambia de criterio: sigue siendo el mismo entrenador

// ---------------------------------------------------------------------
// Bonus: ¡Pika pika!
// ---------------------------------------------------------------------

object pikachu inherits EspecieQueEvolucionaConPiedra(evolucion = raichu) {}
object raichu  inherits EspecieFinal {}
