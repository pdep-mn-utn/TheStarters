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

// Lo común a toda especie que evoluciona: a qué especie y cómo se hace
class EspecieQueEvoluciona inherits Especie {
  const evolucion

  override method puedeEvolucionar() = true

  method evolucionar(pokemon) { pokemon.evolucionarA(evolucion) }
}

class EspecieQueEvolucionaPorNivel inherits EspecieQueEvoluciona {
  const nivelDeEvolucion

  override method evolucionarSiCorresponde(pokemon) {
    if (pokemon.nivel() == nivelDeEvolucion) self.evolucionar(pokemon)
  }
}

class EspecieQueEvolucionaConPiedra inherits EspecieQueEvoluciona {
  override method recibirPiedraTrueno(pokemon) { self.evolucionar(pokemon) }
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
  override method nivelMaximo() = super() * 2
}

// Ultraball y Masterball no tienen nada que distinga a una de otra:
// alcanza con un objeto de cada una, que puede estar en varias mochilas
object ultraball inherits Pokebola {
  override method condicionDeCaptura(pokemon) = pokemon.puedeEvolucionar()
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
  method tieneEquipoTotalmenteEvolucionado() = equipo.all({ pokemon => !pokemon.puedeEvolucionar() })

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

  method tienePokemon() = !equipo.isEmpty()

  method validarQuePuedeCombatir() {
    if (!self.tienePokemon())
      throw new DomainException(message = nombre + " no tiene pokémon para combatir")
  }

  method desafiar(rival) {
    self.validarQuePuedeCombatir()
    rival.validarQuePuedeCombatir()
    if (self.nivelDelMasFuerte() >= rival.nivelDelMasFuerte())
      self.ganarContra(rival)
    else
      rival.ganarContra(self)
  }

  method ganarContra(rival) {
    self.pokemonMasFuerte().ganarCombate()
    vencidos.add(rival)
  }

  method vencio(rival) = vencidos.contains(rival)
  method cantidadDeVencidos() = vencidos.size()            

  method superadoPor(retador) = retador.vencio(self)

  method esMaestroPokemon() = criterioDeMaestria.esMaestro(self)
}

// Yo, entrenador
const matias = new Entrenador(nombre = "Matías", equipo = #{chispa}, mochila = [new Pokeball(potencia = 20), new Superball(potencia = 20), ultraball])

// ---------------------------------------------------------------------
// Punto 3: ¡Te reto!  
// ---------------------------------------------------------------------

class Gimnasio {
  const desafios = []
  method superadoPor(retador) = desafios.all({ desafio => desafio.superadoPor(retador) })
}

// Gimnasio de Ciudad Plateada
const geodude = new EspecieFinal()
const onix = new EspecieFinal()

const rocoso = new Pokemon(apodo = "Rocoso", especie = geodude, nivel = 10, salvaje = false)
const campista = new Entrenador(nombre = "Campista", equipo = #{rocoso})

const rocky = new Pokemon(apodo = "Rocky", especie = onix, nivel = 14, salvaje = false)
const brock = new Entrenador(nombre = "Brock", equipo = #{rocky})

const gimnasioPlateada = new Gimnasio(desafios = [campista, brock])

// Gimnasio de la Meseta Añil: adentro están el gimnasio de Ciudad Plateada y el entrenador de élite Ash
const charizardDeAsh = new Pokemon(apodo = "Charizard de Ash", especie = charizard, nivel = 40, salvaje = false)
const ash = new Entrenador(nombre = "Ash", equipo = #{charizardDeAsh})

const gimnasioMesetaAnil = new Gimnasio(desafios = [gimnasioPlateada, ash])

// En consola:
//   9.times({ _ => chispa.subirDeNivel() })  // Chispa pasa de nivel 5 a 14
//   matias.desafiar(campista)                // 14 vs 10: gana; Chispa sube a 15
//   matias.desafiar(brock)                   // 15 vs 14: gana; Chispa sube a 16 y evoluciona
//   gimnasioPlateada.superadoPor(matias)     // true
//   gimnasioMesetaAnil.superadoPor(matias)   // false: todavía falta vencer a Ash

// ---------------------------------------------------------------------
// Punto 4: ¿Sos un Maestro Pokémon? 
// ---------------------------------------------------------------------

object campeon {
  const gimnasio = gimnasioMesetaAnil
  method esMaestro(entrenador) = gimnasio.superadoPor(entrenador)
}

object criador {
  method esMaestro(entrenador) = entrenador.tieneEquipoTotalmenteEvolucionado()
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

const pikachu = new EspecieQueEvolucionaConPiedra(evolucion = raichu)
const raichu = new EspecieFinal()
