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

  method nivelMaximo() = 50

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
  method nivelMinimoParaPiedra() = 20

  override method recibirPiedraTrueno(pokemon) {
    self.validarNivelParaPiedra(pokemon)
    pokemon.evolucionarA(evolucion)
  }

  method validarNivelParaPiedra(pokemon) {
    if (pokemon.nivel() < self.nivelMinimoParaPiedra())
      throw new DomainException(message = pokemon.apodo() + " necesita nivel 20 para evolucionar con Piedra Trueno")
  }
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

class Pokeball  inherits PokebolaConNivelMaximo(nivelMaximo = 15) {}
class Superball inherits PokebolaConNivelMaximo(nivelMaximo = 30) {}

class Ultraball inherits Pokebola {
  override method condicionDeCaptura(pokemon) = !pokemon.puedeEvolucionar()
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

  // [P3] Combate
  method pokemonMasFuerte() = equipo.max({ pokemon => pokemon.nivel() })
  method nivelDelMasFuerte() = self.pokemonMasFuerte().nivel()

  method desafiar(rival) {
    if (self.nivelDelMasFuerte() > rival.nivelDelMasFuerte())   // empate: gana el desafiado
      self.ganarContra(rival)
    else
      rival.ganarContra(self)
  }

  method ganarContra(rival) {
    self.pokemonMasFuerte().subirDeNivel()
    vencidos.add(rival)
  }

  method vencio(rival) = vencidos.contains(rival)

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

// Gimnasio de Ciudad Celeste: el último entrenador es la líder
object goldeen inherits EspecieFinal {}
object starmie inherits EspecieFinal {}

object aleta     inherits Pokemon(apodo = "Aleta", especie = goldeen, nivel = 15, salvaje = false) {}
object nadadora  inherits Entrenador(nombre = "Nadadora", equipo = #{aleta}) {}

object estrella inherits Pokemon(apodo = "Estrella", especie = starmie, nivel = 18, salvaje = false) {}
object misty    inherits Entrenador(nombre = "Misty", equipo = #{estrella}) {}

object gimnasioCeleste inherits DesafioCompuesto(desafios = [nadadora, misty]) {}

// La Liga de este parcial: el gimnasio (compuesto) y el campeón Gary (hoja)
object blastoise inherits EspecieFinal {}   // no es de la familia elegida: alcanza como especie sin evolución
object blastoiseDeGary inherits Pokemon(apodo = "Blastoise de Gary", especie = blastoise, nivel = 40, salvaje = false) {}
object gary inherits Entrenador(nombre = "Gary", equipo = #{blastoiseDeGary}) {}

object ligaPokemon inherits DesafioCompuesto(desafios = [gimnasioCeleste, gary]) {}

// En consola:
//   14.times({ _ => chispa.subirDeNivel() }) // Chispa pasa de nivel 5 a 19 (evoluciona en el 16)
//   matias.desafiar(nadadora)                // 19 vs 15: gana; Chispa sube a 20
//   matias.desafiar(misty)                   // 20 vs 18: gana; Chispa sube a 21
//   gimnasioCeleste.superadoPor(matias)      // true
//   20.times({ _ => chispa.subirDeNivel() }) // de 21 a 41 (evoluciona a charizard en el 36)
//   matias.desafiar(gary)                    // 41 vs 40: gana (con 40 empataría y perdería)
//   ligaPokemon.superadoPor(matias)          // true

// ---------------------------------------------------------------------
// Punto 4: ¿Sos un Maestro Pokémon?  
// ---------------------------------------------------------------------

object campeon {
  const liga = ligaPokemon
  method esMaestro(entrenador) = liga.superadoPor(entrenador)
}

object veterano {
  method nivelMinimo() = 40
  method esMaestro(entrenador) = entrenador.nivelDelMasFuerte() >= self.nivelMinimo()
}

object completo {
  method esMaestro(entrenador) = entrenador.tieneEquipoCompleto()
}

// En consola:
//   matias.criterioDeMaestria(veterano)      // cambia de criterio: sigue siendo el mismo entrenador

// ---------------------------------------------------------------------
// Bonus: ¡Pika pika!
// ---------------------------------------------------------------------

object pikachu inherits EspecieQueEvolucionaConPiedra(evolucion = raichu) {}
object raichu  inherits EspecieFinal {}
