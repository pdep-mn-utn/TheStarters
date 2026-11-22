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
    especie.evolucionarSiCorresponde(self)
  }

  method estaEnNivelMaximo() = nivel == self.nivelMaximo()

  method validarNivelMaximo() {
    if (self.estaEnNivelMaximo())
      throw new DomainException(message = apodo + " ya está en el nivel máximo")
  }

  method evolucionarA(nuevaEspecie) { especie = nuevaEspecie }

  method ganarCombate() {
    if (!self.estaEnNivelMaximo()) self.subirDeNivel()
  }

  method esSalvaje() = salvaje                              
  method serCapturado() { salvaje = false }                 
  method puedeEvolucionar() = especie.puedeEvolucionar()   

  method recibirPiedraTrueno() { especie.recibirPiedraTrueno(self) }   
}

// Por defecto, ni subir de nivel ni la Piedra Trueno hacen evolucionar:
// cada especie redefine solamente lo que sí la hace evolucionar
class Especie {
  method puedeEvolucionar()

  method evolucionarSiCorresponde(pokemon) { }

  method recibirPiedraTrueno(pokemon) {
    throw new DomainException(message = pokemon.apodo() + " no evoluciona con Piedra Trueno")
  }
}

class EspecieFinal inherits Especie {
  override method puedeEvolucionar() = false
}

class EspecieQueEvolucionaPorNivel inherits Especie {
  const evolucion
  const nivelDeEvolucion

  override method puedeEvolucionar() = true

  override method evolucionarSiCorresponde(pokemon) {
    if (pokemon.nivel() == nivelDeEvolucion) pokemon.evolucionarA(evolucion)
  }
}

class EspecieQueEvolucionaConPiedra inherits Especie {
  const evolucion

  override method puedeEvolucionar() = true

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
const charmander = new EspecieQueEvolucionaPorNivel(evolucion = charmeleon, nivelDeEvolucion = 16)
const charmeleon = new EspecieQueEvolucionaPorNivel(evolucion = charizard,  nivelDeEvolucion = 36)
const charizard = new EspecieFinal()

// Mi starter (nivel 5); desde el punto 2 ya no es salvaje: está en el equipo de matias
const chispa = new Pokemon(apodo = "Chispa", especie = charmander, nivel = 5, salvaje = false)

// ---------------------------------------------------------------------
// Punto 2: ¡Pokébola, ve!  
// ---------------------------------------------------------------------

class Pokebola {                                    
  method captura(pokemon) = pokemon.esSalvaje() && self.condicionDeCaptura(pokemon)
  method condicionDeCaptura(pokemon)                
}

// Cada Pokéball y cada Superball tiene su propia potencia: son instancias.
class Pokeball inherits Pokebola {
  const potencia

  method nivelMaximo() = potencia
  override method condicionDeCaptura(pokemon) = pokemon.nivel() <= self.nivelMaximo()
}

class Superball inherits Pokeball {
  override method nivelMaximo() = super() + 10
}

// Ultraball y Masterball no tienen nada que distinga a una de otra:
// alcanza con un objeto de cada una, que puede estar en varias mochilas
object ultraball inherits Pokebola {
  override method condicionDeCaptura(pokemon) = !pokemon.puedeEvolucionar()
}

object masterball inherits Pokebola {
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
    self.pokemonMasFuerte().ganarCombate()
    vencidos.add(rival)
  }

  method vencio(rival) = vencidos.contains(rival)

  method superadoPor(retador) = retador.vencio(self)

  method esMaestroPokemon() = criterioDeMaestria.esMaestro(self)
}

// Yo, entrenador
const matias = new Entrenador(nombre = "Matías", equipo = #{chispa}, mochila = [new Pokeball(potencia = 15), new Superball(potencia = 20), ultraball])

// ---------------------------------------------------------------------
// Punto 3: ¡Te reto! 
// ---------------------------------------------------------------------

class DesafioCompuesto {
  const desafios = []
  method superadoPor(retador) = desafios.all({ desafio => desafio.superadoPor(retador) })
}

// Gimnasio de Ciudad Celeste: el último entrenador es la líder
const goldeen = new EspecieFinal()
const starmie = new EspecieFinal()

const aleta = new Pokemon(apodo = "Aleta", especie = goldeen, nivel = 15, salvaje = false)
const nadadora = new Entrenador(nombre = "Nadadora", equipo = #{aleta})

const estrella = new Pokemon(apodo = "Estrella", especie = starmie, nivel = 18, salvaje = false)
const misty = new Entrenador(nombre = "Misty", equipo = #{estrella})

const gimnasioCeleste = new DesafioCompuesto(desafios = [nadadora, misty])

// La Liga de este parcial: el gimnasio (compuesto) y el campeón Gary (hoja)
const blastoise = new EspecieFinal()   // no es de la familia elegida: alcanza como especie sin evolución
const blastoiseDeGary = new Pokemon(apodo = "Blastoise de Gary", especie = blastoise, nivel = 40, salvaje = false)
const gary = new Entrenador(nombre = "Gary", equipo = #{blastoiseDeGary})

const ligaPokemon = new DesafioCompuesto(desafios = [gimnasioCeleste, gary])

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

const pikachu = new EspecieQueEvolucionaConPiedra(evolucion = raichu)
const raichu = new EspecieFinal()
