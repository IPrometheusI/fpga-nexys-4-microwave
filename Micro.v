`timescale 1ns / 1ps

module clock_divider(
    input wire clk_in,  // Reloj de entrada (100 MHz)
    output reg clk_out,  
    output reg clk_400Hz,
    output reg clk_1kHz,
    output reg clk_10k
);
// Asume un reloj de entrada de 100 MHz y desea un reloj de salida de 1 kHz
// Calcula el número necesario de ciclos de reloj de entrada para un ciclo del reloj de salida
parameter DIVISOR = 50000;
reg [16:0] counter = 0;  // Contador suficientemente grande para el valor de división
reg [18:0] counter2 = 0;
reg [16:0] counter3 = 0;
reg [14:0] counter4 = 0;

always @(posedge clk_in) begin
    counter <= counter + 1;
    counter2 <= counter2 + 1;
    counter3 <= counter3 + 1;
    counter4 <= counter4 + 1;
    if (counter >= (DIVISOR-1)) begin
        counter <= 0;
        clk_out <= ~clk_out;  // Cambia el estado del reloj de salida
    end
    if (counter2 >= 250000) begin 
        counter2 <= 0;
        clk_400Hz <= ~clk_400Hz;
    end
    if (counter3 >= 20000) begin 
        counter3 <= 0;
        clk_1kHz <= ~clk_1kHz;
    end 
    if (counter4 >= 15000) begin 
        counter4 <= 0;
        clk_10k <= ~clk_10k;
    end
end

endmodule

module clock_segundos(
    input wire clk_in,
    output reg clk_s
);

parameter DIVISOR = 50000000 ;

reg [28:0] counter = 0;  // Contador suficientemente grande para el valor de división

always @(posedge clk_in) begin
    counter <= counter + 1;
    if (counter >= (DIVISOR-1)) begin
        counter <= 0;
        clk_s <= ~clk_s;  // Cambia el estado del reloj de salida
    end
end



endmodule

module tiempo(
    input  wire clk_s,
    output reg [5:0] segundo_out,  
    output reg [5:0] minuto_out,
    output reg [4:0] hora_out,
    input wire modify_hour, 
    input wire modify_min,
    input wire plus, 
    input wire minus
);
    reg [5:0] segundo = 4;  // 6 bits to represent 0 to 59
    reg [5:0] minuto = 52;  // 6 bits to represent 0 to 59
    reg [4:0] hora = 19;    // 5 bits to represent 0 to 23


    always @(posedge clk_s) begin
        if ((modify_hour == 0) && (modify_min == 0)) begin
                segundo <= segundo + 1;
                if (segundo == 59) begin  
                    segundo <= 0;
                    minuto <= minuto + 1;
                    if (minuto == 59) begin
                        minuto <= 0;
                        hora <= hora + 1;
                        if (hora == 23) begin
                            hora <= 0;
                        end
                    end
                end
        end else if (modify_hour && (modify_min == 0)) begin 
        
            if (plus && (minus == 0) && (hora < 23)) begin 

                hora <= hora + 1;
                
            end else if ((plus == 0) && minus && (hora > 0)) begin 
            
                hora <= hora - 1;
            end
            
        end else if ((modify_hour == 0) && modify_min) begin 
        
            if (plus && (minus == 0) && (minuto < 60)) begin 

                minuto <= minuto + 1;
                
            end else if ((plus == 0) && minus && (minuto > 0)) begin 
            
                minuto <= minuto - 1;
            end
        end
        segundo_out <= segundo;
        minuto_out <= minuto;
        hora_out <= hora;
    end
endmodule


module audio(

    input wire clk,
    input wire clk_1, //400
    input wire clk_2, //10000
    input wire clk_3, //4000
    input wire [3:0] state,
    output reg out,
    output reg aud_sd,
    input wire activation,
    input wire [8:0] buttons

);
    reg [8:0] bttn_state = 9'b000000000;
    reg [12:0] bttn_counter = 0;
    wire counter_done = (bttn_counter >= 4_000); 
    always @(posedge clk) begin 
        
        
        //button sound 
        if (!bttn_state && (state != 5)) begin
            bttn_counter <= 0;
        end
        if (buttons != 9'b000000000) begin
                if (!counter_done) begin
                    bttn_counter <= bttn_counter + 1;  // Incrementa el contador
                    out <= clk_3;     // Activa pwm_out mientras el contador no haya terminado
                end else begin
                    out <= 0;           // Desactiva pwm_out después de 1 segundo
                    bttn_counter <= 0;           // Reinicia el contador después de 1 segundo
                end
        
            bttn_state <= buttons;
        
        end else if (activation) begin 
                
                //finished process alarm
                out <= clk_2;
                aud_sd <= 1;
                
        end else if (state != 5) begin
                
                //sonido de calentamiento 
                out <= clk_1;
                aud_sd <= 1;
        end else begin 
                
                //out <= 0;
                aud_sd <= 1;
        end
    
    
    end
endmodule


module sonido_final(
    input wire clk_s,
    input wire activacion,
    output reg [16:0] leds,
    
    output reg activacion_out
);

    reg [2:0] contador = 0;  // Registro contador con un tamaño adecuado para contar hasta 3

    // Inicialización para asegurar un estado conocido en el reset
    initial begin
        leds = 0;
        activacion_out = 0;
    end

    always @(negedge clk_s) begin
        if (activacion && contador < 6) begin 
        
            leds <= ~leds;
            contador <= contador + 1;
            activacion_out <= 1;
        
        end else begin
        
            leds <= 0;
            contador <= 0;
            activacion_out <= 0; 
        
        end
    end
endmodule




module timer(
    input wire clk_s,  // Señal de reloj cada segundo
    
    input wire button_s_60,  // Botón para iniciar el temporizador de 60 segundos
    input wire button_s_10,  // Botón para iniciar el temporizador de 10 segundos
    input wire button_s_1,   // Botón para iniciar el temporizador de 1 segundo
    
    input wire descongelar, //boton 
    input wire palomitas, //boton
    input wire mantequilla, //boton
    input wire pizza, //boton
    
    output reg [10:0] segundo_60_out,   // Salida del contador de 60 segundos
    output reg [10:0] segundo_10_out,  // Salida del contador de 10 segundos
    output reg [10:0] segundo_1_out,   // Salida del contador de 1 segundo
   
    output reg [5:0] segundo_descongelar_out,  // Salida del contador de descongelar (20 segundos)
    output reg [5:0] segundo_palomitas_out,    // Salida del contador de palomitas (10 segundos)
    output reg [5:0] segundo_mantequilla_out,  // Salida del contador de mantequilla (5 segundos)
    output reg [5:0] segundo_pizza_out,        // Salida del contador de pizza (15 segundos)

    input wire [3:0] state,  // Estado actual del sistema
    output reg [3:0] state_finish,  // Estado de finalización para indicar el fin del temporizador
    
    
    input wire activation_sound,
    output reg finish_sound,
    input wire start, 
    input wire cancel,
    
    output reg [9:0] display_100,
    output reg [9:0] display_350,
    output reg [9:0] display_700

    
);

    reg [10:0] segundo_60 = 60;
    reg [10:0] segundo_10 = 10;
    reg [10:0] segundo_1 = 1;
    
    reg [9:0] local_100 = 100;
    reg [9:0] local_350 = 350;
    reg [9:0] local_700 = 700;
    
    reg [5:0] segundo_descongelar = 20;
    reg [5:0] segundo_palomitas = 10;
    reg [5:0] segundo_mantequilla = 5;
    reg [5:0] segundo_pizza = 15; 

    
    reg active_60 = 0, active_10 = 0, active_1 = 0; //Variables de control latch
    reg active_descongelar = 0, active_palomitas = 0, active_mantequilla = 0, active_pizza = 0;
    
    reg [2:0] counter;
    reg [2:0] cancel_count;
    reg finish_count = 0;
    reg [3:0] last_state;
    reg [10:0] maximo_10 = 10;
    reg [10:0] maximo_60 = 60;
    reg [10:0] maximo_1 = 1;
    //reg finish_sound = 0;  // Variable para controlar la señal de sonido de finalización
    initial begin 
        finish_sound = 0;
    end

    always @(posedge clk_s) begin
        // Lógica común para resetear al estado IDLE
        if (counter == 6) begin 
            finish_sound = activation_sound;
            counter <= 0;
                
        end else begin
           
            counter = counter + 1; 
        end
        
        if (cancel) begin
        
            maximo_1 = 1;
            maximo_10 = 10;
            maximo_60 = 60;
            active_60 = 0;
            active_10 = 0;
            active_1 = 0;
            segundo_60 = 60;
            segundo_10 = 10;
            segundo_1 = 1;
        end
 
        if (state != 2 && state != 3 && state != 4 && state != 6 && state != 7 && state != 8 && state != 9 && state != 10 && state != 11 && state != 12 ) begin
        
                if (state == 5 && cancel_count == 0) begin
                    
                    cancel_count <= 1;
        
                end else if (cancel_count && start) begin
                
                    cancel_count = 0;
                    state_finish = last_state;
                
                end else if ((cancel_count && state == 5 && cancel) || finish_count ) begin
                    
                    active_60 = 0;
                    active_10 = 0;
                    active_1 = 0;
                    active_descongelar = 0;
                    active_palomitas = 0;
                    active_mantequilla = 0;
                    active_pizza = 0;
                    
                    segundo_60 = 60;
                    segundo_10 = 10;
                    segundo_1 = 1;
                    
                    segundo_descongelar = 20;
                    segundo_palomitas = 10;
                    segundo_mantequilla = 5;
                    segundo_pizza = 15;
                    
                    state_finish = 5;
                    
                    maximo_1 = 1;
                    maximo_10 = 10;
                    maximo_60 = 60;
                    
                    finish_count = 0;
                    last_state = 5;
          
                end          
        end

        // Temporizador de 60 segundos
        if ((button_s_60 || active_60) && state == 2) begin
        
            if (button_s_60 && active_60) begin
            
                segundo_60 = segundo_60 + 60;
                maximo_60 = segundo_60;
            end
            active_60 <= 1;
            state_finish <= 2;
            
            if (segundo_60 == 0) begin
                active_60 <= 0;
                finish_count <= 1;
                finish_sound <= 1;
                counter <= 0;
                segundo_60 <= 60;
                state_finish <= 5;  // Cambiar el estado a 5 indicando que el temporizador ha terminado
                maximo_60 = segundo_60;
            end else if (start || ((segundo_60 < maximo_60) && (segundo_60 >=1))) begin
                segundo_60 <= segundo_60 - 1;
                last_state = 2;
            end
        end 
        segundo_60_out <= segundo_60;

        // Temporizador de 10 segundos
        
        if ((button_s_10 || active_10) && state == 3) begin
            
            if (button_s_10 && active_10) begin
            
                segundo_10 = segundo_10 + 10;
                maximo_10 = segundo_10;
            end
            active_10 <= 1;
            state_finish <= 3;
            
            if (segundo_10 == 0) begin
                active_10 <= 0;
                finish_count <= 1;
                finish_sound <= 1;
                counter <= 0;
                segundo_10 <= 10;
                state_finish <= 5;
                maximo_10 <= segundo_10;
            end else if (start || ((segundo_10 < maximo_10) && (segundo_10 >= 1))) begin
                segundo_10 <= segundo_10 - 1;
                last_state = 3;
            end
        end 
        segundo_10_out <= segundo_10;
        
        if(state == 10)begin          
            display_100 = local_100;
            state_finish = 10;

        end
        
        if(state == 11)begin
            display_350 = local_350;
            state_finish = 11;

        end
        
        if(state == 12)begin
            display_700 = local_700;
            state_finish = 12;

         end

        // Temporizador de 1 segundo
        if ((button_s_1 || active_1) && state == 4) begin
        
            if (button_s_1 && active_1) begin
            
                segundo_1 = segundo_1 + 1;
                maximo_1 = segundo_1;
            end
            active_1 <= 1;
            state_finish <= 4;
            if (segundo_1 == 0) begin
                active_1 <= 0;
                finish_count <= 1;
                finish_sound <= 1;
                counter <= 0;
                segundo_1 <= 1;
                state_finish <= 5;
                maximo_1 = segundo_1;
            end else if (start || ((segundo_1 < maximo_1) && (segundo_1 >= 1))) begin
                segundo_1 <= segundo_1 - 1;
                last_state = 4;
            end
        end 
        segundo_1_out <= segundo_1;
        
        // Temporizador para descongelar
        if ((descongelar || active_descongelar) && state == 6) begin
            active_descongelar <= 1;
            state_finish <= 6;
            if (segundo_descongelar == 0) begin
                active_descongelar <= 0;
                finish_count <= 1;
                finish_sound <= 1;
                counter <= 0;
                segundo_descongelar <= 20; // Reiniciar a 20 segundos
                state_finish <= 5; // Vuelve al estado IDLE
            end else begin
                segundo_descongelar <= segundo_descongelar - 1;
                last_state = 6;
            end
        end
        segundo_descongelar_out <= segundo_descongelar;
    
        // Temporizador para palomitas
        if ((palomitas || active_palomitas) && state == 7) begin
            active_palomitas <= 1;
            state_finish <= 7;
            if (segundo_palomitas == 0) begin
                active_palomitas <= 0;
                finish_count <= 1;
                finish_sound <= 1;
                counter <= 0;
                segundo_palomitas <= 10; // Reiniciar a 10 segundos
                state_finish <= 5; // Vuelve al estado IDLE
            end else begin
                segundo_palomitas <= segundo_palomitas - 1;
                last_state = 7;
            end
        end
        segundo_palomitas_out <= segundo_palomitas;
    
        // Temporizador para mantequilla
        if ((mantequilla || active_mantequilla) && state == 8) begin
            active_mantequilla <= 1;
            state_finish <= 8;
            if (segundo_mantequilla == 0) begin
                active_mantequilla <= 0;
                finish_count <= 1;
                finish_sound <= 1;
                counter <= 0;
                segundo_mantequilla <= 5; // Reiniciar a 5 segundos
                state_finish <= 5; // Vuelve al estado IDLE
            end else begin
                segundo_mantequilla <= segundo_mantequilla - 1;
                last_state = 8;
            end
        end
        segundo_mantequilla_out <= segundo_mantequilla;
    
        // Temporizador para pizza
        if ((pizza || active_pizza) && state == 9) begin
            active_pizza <= 1;
            state_finish <= 9;
            if (segundo_pizza == 0) begin
                active_pizza <= 0;
                finish_count <= 1;
                finish_sound <= 1;
                counter <= 0;
                segundo_pizza <= 15; // Reiniciar a 15 segundos
                state_finish <= 5; // Vuelve al estado IDLE
            end else begin
                segundo_pizza <= segundo_pizza - 1;
                last_state = 9;
            end
        end
        segundo_pizza_out <= segundo_pizza;
                       
    end
endmodule





module estado(
    input wire clk,
    input wire start,
    input wire cancel, 
    input wire sec_60,
    input wire sec_10,
    input wire sec_1,
    
    input wire descongelar,
    input wire palomitas,
    input wire mantequilla,
    input wire pizza,
    
    input wire boton_100,
    input wire boton_350,
    input wire boton_700,
        
    output reg [3:0] state,
    input wire [3:0] state_finish
);

always @(posedge clk) begin
    if (start) begin
       state <= state_finish;  // Estado para 'start'
    end else 
    if (cancel) begin
        state <= 5;  // IDLE
    end else if (sec_60) begin
        state <= 2;  // Estado para 'sec_60'
    end else if (sec_10) begin
        state <= 3;  // Estado para 'sec_10'
    end else if (sec_1) begin
        state <= 4;  // Estado para 'sec_1'
    end else if (descongelar) begin
        state <= 6;  // Estado para 'descongelar'
    end else if (palomitas) begin
        state <= 7;  // Estado para 'palomitas'
    end else if (mantequilla) begin
        state <= 8;  // Estado para 'mantequilla'
    end else if (pizza) begin
        state <= 9;  // Estado para 'pizza'
    end else if (boton_100) begin
        state <= 10;  // Estado para '100W' 
    end else if (boton_350) begin
        state <= 11;  // Estado para '300W' 
    end else if (boton_700) begin
        state <= 12;  // Estado para '700W' 
    end else if (state_finish == 5) begin
        state <= state_finish;  // Utiliza state_finish si no se activa ninguna otra entrada
    end 
end

endmodule





module decoder(
    
    input wire [3:0] number,
    input wire clk_out,
    
    output reg [7:0] displays,
    output reg [6:0] segments,
    
    input wire [5:0] segundo_out,
    input wire [5:0] minuto_out,
    input wire [4:0] hora_out,
    
    input wire [10:0] segundo_60_out,
    input wire [10:0] segundo_10_out,
    input wire [10:0] segundo_1_out,
    
    input wire [5:0] segundo_descongelar_out,
    input wire [5:0] segundo_palomitas_out,
    input wire [5:0] segundo_mantequilla_out,
    input wire [5:0] segundo_pizza_out,
    
    input wire [3:0] state,
    

    
    input wire [9:0] display_100,
    
    input wire [9:0] display_350,

    input wire [9:0] display_700

);


    integer i;
    reg [9:0] segment_table [0:962];  // Segment table declaration
    initial begin
        for (i = 0; i < 960; i = i + 10) begin
            //a b c d e f g
            //0 0 1 1 0 0 0
            segment_table[i + 0] = 7'b0000001; // Display 0
            segment_table[i + 1] = 7'b1001111; // Display 1
            segment_table[i + 2] = 7'b0010010; // Display 2
            segment_table[i + 3] = 7'b0000110; // Display 3
            segment_table[i + 4] = 7'b1001100; // Display 4
            segment_table[i + 5] = 7'b0100100; // Display 5
            segment_table[i + 6] = 7'b0100000; // Display 6
            segment_table[i + 7] = 7'b0001111; // Display 7
            segment_table[i + 8] = 7'b0000000; // Display 8
            segment_table[i + 9] = 7'b0000100; // Display 9
        end
            segment_table[961] = 7'b1111111;  // Caso del display apagado
        
            segment_table[962] = 7'b0011000;  // Letra P de ´potencia
         

    end
    
    
     always @(posedge clk_out) begin
        case (number)
            0: displays <= 8'b11111110; // Activate first display
            1: displays <= 8'b11111101; // Activate second display
            2: displays <= 8'b11110111; // Activate third display
            3: displays <= 8'b11101111; // Activate fourth display
            4: displays <= 8'b10111111; // Activate fifth display
            5: displays <= 8'b01111111; // Activate sixth display & power
            6: displays <= 8'b11011111; // Activate the unit display for power tents
            7: displays <= 8'b11111011;
            default: displays <= 8'b11111111; // Turn off all segments
        endcase
     ////////////LOGICA COMBINACIONAL DEL ESTADO DE WATAJE//////////////////////// 
     
          if (number == 0  && state == 10)begin
         segments <= segment_table[961];  
     end
     
     
          if (number == 1  && state == 10)begin
         segments <= segment_table[961];  
     end
     
     
          if (number == 2  && state == 10)begin
         segments <= segment_table[961];  
     end
     
           if (number == 7  && state == 10)begin
         segments <= segment_table[961];  
     end
     
        if (number == 5  && state == 10)begin
         segments <= segment_table[962];  
     end
     
     
          if (number == 4  && state == 10)begin
         segments <= segment_table[1];  
     end
     
     
          if (number == 6  && state == 10)begin
         segments <= segment_table[0];  
     end
     
     
     
          if (number == 3 && state == 10)begin
         segments <= segment_table[0];  
     end


//////////////////////////////////////////////////////////////////////////////////

         if (number == 0  && state == 11)begin
         segments <= segment_table[961];  
     end
     
     
          if (number == 1  && state == 11)begin
         segments <= segment_table[961];  
     end
     
     
          if (number == 2  && state == 11)begin
         segments <= segment_table[961];  
     end
     
                if (number == 7  && state == 11)begin
         segments <= segment_table[961];  
     end

        if (number == 5  && state == 11)begin
         segments <= segment_table[962];  
     end
     
     
          if (number == 4  && state == 11)begin
         segments <= segment_table[3];  
     end
     
     
          if (number == 6  && state == 11)begin
         segments <= segment_table[5];  
     end
     
     
     
          if (number == 3  && state == 11)begin
         segments <= segment_table[0];  
     end
     
     
     //////////////////////////////////////////////////////////////////////////////////
          
         if (number == 0  && state == 12)begin
         segments <= segment_table[961];  
     end
     
     
          if (number == 1  && state == 12)begin
         segments <= segment_table[961];  
     end
     
     
          if (number == 2  && state == 12)begin
         segments <= segment_table[961];  
     end
     
     
        if (number == 7  && state == 12)begin
         segments <= segment_table[961];  
     end

        if (number == 5  && state == 12)begin
         segments <= segment_table[962];  
     end
     
     
          if (number == 4  && state == 12)begin
         segments <= segment_table[7];  
     end
     
     
          if (number == 6  && state == 12)begin
         segments <= segment_table[0];  
     end
     
     
          if (number == 3  && state == 12)begin
         segments <= segment_table[0];  
     end
   
  ////////////LOGICA COMBINACIONAL DEL ESTADO IDLE//////////////////////// 
  
            if (number == 0 && state == 5)begin 
        segments <= segment_table[segundo_out];  
        end
        
            if (number == 1 && state == 5)begin 
        segments <= segment_table[segundo_out/10];  
        end
        
            if (number == 2 && state == 5)begin 
        segments <= segment_table[minuto_out];  
        end
       
           if (number == 3 && state == 5)begin 
        segments <= segment_table[minuto_out/10];  
        end
        
            if (number == 4 && state == 5)begin 
        segments <= segment_table[hora_out];  
        end
       
            if (number == 5 && state == 5)begin 
        segments <= segment_table[hora_out/10];  
        end    
        
            if (number == 6 && state == 5)begin 
        segments <= segment_table[961];  
        end 
        
        
     ////////////LOGICA COMBINACIONAL DEL ESTADO TIMER_60S//////////////////////// 
 
             if (number == 0 && state == 2)begin 
        segments <= segment_table[segundo_60_out % 10];  
        end
        
            if (number == 1 && state == 2)begin 
        segments <= segment_table[(segundo_60_out/10) % 10];  
        end
        
            if (number == 7 && state == 2)begin 
        segments <= segment_table[(segundo_60_out/100) % 10];  
        end
        
            if (number == 2 && state == 2)begin 
        segments <= segment_table[961];  
        end
       
           if (number == 3 && state == 2)begin 
        segments <= segment_table[961];  
        end
        
            if (number == 4 && state == 2)begin 
        segments <= segment_table[961];  
        end
       
            if (number == 5 && state == 2)begin 
        segments <= segment_table[961];  
        end    
        
            if (number == 6 && state == 2)begin 
        segments <= segment_table[961];  
        end 
        
        
          ////////////LOGICA COMBINACIONAL DEL ESTADO TIMER_10S//////////////////////// 
             if (number == 0 && state == 3)begin 
        segments <= segment_table[segundo_10_out % 10];  
        end
        
            if (number == 1 && state == 3)begin 
        segments <= segment_table[(segundo_10_out/10) % 10];  
        end
        
            if (number == 7 && state == 3)begin 
        segments <= segment_table[segundo_10_out/100];  
        end
                
            if (number == 2 && state == 3)begin 
        segments <= segment_table[961];  
        end
       
           if (number == 3 && state == 3)begin 
        segments <= segment_table[961];  
        end
        
            if (number == 4 && state == 3)begin 
        segments <= segment_table[961];  
        end
       
            if (number == 5 && state == 3)begin 
        segments <= segment_table[961];  
        end 
        
            if (number == 6 && state == 3)begin 
        segments <= segment_table[961];  
        end    
        
       
       ////////////LOGICA COMBINACIONAL DEL ESTADO TIMER_1S//////////////////////// 
             if (number == 0 && state == 4)begin 
        segments <= segment_table[segundo_1_out];  
        end
        
            if (number == 1 && state == 4)begin 
        segments <= segment_table[segundo_1_out/10];  
        end
        
            if (number == 7 && state == 4)begin 
        segments <= segment_table[segundo_1_out/100];  
        end
        
            if (number == 2 && state == 4)begin 
        segments <= segment_table[961];  
        end
       
           if (number == 3 && state == 4)begin 
        segments <= segment_table[961];  
        end
        
            if (number == 4 && state == 4)begin 
        segments <= segment_table[961];  
        end
       
            if (number == 5 && state == 4)begin 
        segments <= segment_table[961];  
        end
        
           if (number == 6 && state == 4)begin 
        segments <= segment_table[961];  
        end  
        
        
        //////////LOGICA COMBINACIONAL DEL ESTADO DESCONGELAR//////////////////////// 
            if (number == 0 && state == 6) begin 
                segments <= segment_table[segundo_descongelar_out];  
            end
            
            if (number == 1 && state == 6) begin 
                segments <= segment_table[segundo_descongelar_out / 10];  
            end
            
            if (number == 2 && state == 6) begin 
                segments <= segment_table[961];  
            end
            
            if (number == 3 && state == 6) begin 
                segments <= segment_table[961];  
            end
            
            if (number == 4 && state == 6) begin 
                segments <= segment_table[961];  
            end
            
            if (number == 5 && state == 6) begin 
                segments <= segment_table[961];  
            end
            
               if (number == 6 && state == 6)begin 
            segments <= segment_table[961];  
        end      
            
            //////////LOGICA COMBINACIONAL DEL ESTADO PALOMITAS//////////////////////// 
            if (number == 0 && state == 7) begin 
                segments <= segment_table[segundo_palomitas_out];  
            end
            
            if (number == 1 && state == 7) begin 
                segments <= segment_table[segundo_palomitas_out / 10];  
            end
            
            if (number == 2 && state == 7) begin 
                segments <= segment_table[961];  
            end
            
            if (number == 3 && state == 7) begin 
                segments <= segment_table[961];  
            end
            
            if (number == 4 && state == 7) begin 
                segments <= segment_table[961];  
            end
            
            if (number == 5 && state == 7) begin 
                segments <= segment_table[961];  
            end
            
                        if (number == 6 && state == 7)begin 
        segments <= segment_table[961];  
        end 
            
            //////////LOGICA COMBINACIONAL DEL ESTADO MANTEQUILLA//////////////////////// 
            if (number == 0 && state == 8) begin 
                segments <= segment_table[segundo_mantequilla_out];  
            end
            
            if (number == 1 && state == 8) begin 
                segments <= segment_table[961];  // Mantequilla dura 5 segundos, solo usa el primer display
            end
            
            if (number == 2 && state == 8) begin 
                segments <= segment_table[961];  
            end
            
            if (number == 3 && state == 8) begin 
                segments <= segment_table[961];  
            end
            
            if (number == 4 && state == 8) begin 
                segments <= segment_table[961];  
            end
            
            if (number == 5 && state == 8) begin 
                segments <= segment_table[961];  
            end
            
                        if (number == 6 && state == 8)begin 
        segments <= segment_table[961];  
        end 
            
            //////////LOGICA COMBINACIONAL DEL ESTADO PIZZA//////////////////////// 
            if (number == 0 && state == 9) begin 
                segments <= segment_table[segundo_pizza_out];  
            end
            
            if (number == 1 && state == 9) begin 
                segments <= segment_table[segundo_pizza_out / 10];  
            end
            
            if (number == 2 && state == 9) begin 
                segments <= segment_table[961];  
            end
            
            if (number == 3 && state == 9) begin 
                segments <= segment_table[961];  
            end
            
            if (number == 4 && state == 9) begin 
                segments <= segment_table[961];  
            end
            
            if (number == 5 && state == 9) begin 
                segments <= segment_table[961];  
            end

            if (number == 6 && state == 9)begin 
        segments <= segment_table[961];  
        end 
        
end        
    

endmodule 


module Micro(
    input wire clk, 
    
    output wire [7:0] displays,
    output wire [6:0] segments,
    
    
    input wire up_start,
    input wire right_60,
    input wire down_cancel,
    input wire left_1,
    input wire center_10,
    
    input wire button_descongelar,
    input wire button_palomitas,
    input wire button_mantequilla,
    input wire button_pizza,
    
    output wire aud_sd,
    output wire [15:0] leds,
    output wire aux,
    
    input wire mod_hour, 
    input wire mod_min,
    input wire plus,
    input wire minus,
    
    input wire boton_100,
    input wire boton_350,
    input wire boton_700
    
    );

    wire clk_s;
    wire clk_out;
    wire clk_400;
    wire clk_1000;
    wire clk_10k;
    wire [5:0] segundo_out;
    wire [5:0] minuto_out;
    wire [4:0] hora_out;
    
    wire [10:0] segundo_60_out;  // Asumiendo que se usa en timer_60s y decoder
    wire [10:0] segundo_10_out;
    wire [10:0] segundo_1_out;
   
    wire [5:0] segundo_descongelar_out, segundo_palomitas_out, segundo_mantequilla_out, segundo_pizza_out; //variables de comidas

    //assign aux = clk_400;
    //assign aud_sd = 1;
    wire finish_sound;   
    wire activacion_out; 
    wire activation_sound;
    wire [3:0] state;
    wire [3:0] state_finish;  // Salida de timer_60s que podría necesitar manejo
    reg [3:0] number = 0;
    
    wire [8:0] buttons; 
    assign buttons = {up_start, right_60, down_cancel, left_1, center_10, button_descongelar, button_palomitas, button_mantequilla, button_pizza};
    
    //assign leds = 16'b1111_0111_0000_0011; // Encender todos los LEDs

    clock_segundos(
        .clk_in(clk),
        .clk_s(clk_s)
    );

    clock_divider(
        .clk_in(clk), 
        .clk_out(clk_out),
        .clk_400Hz(clk_400),
        .clk_1kHz(clk_1000), //4000
        .clk_10k(clk_10k)
    );

    tiempo(
        .clk_s(clk_s),
        .segundo_out(segundo_out),
        .minuto_out(minuto_out),
        .hora_out(hora_out),
        .modify_hour(mod_hour),
        .modify_min(mod_min),
        .plus(plus),
        .minus(minus)
    );
    
    estado(
        .clk(clk),
        .start(up_start),
        .cancel(down_cancel),
        .sec_60(right_60),
        .sec_10(center_10),
        .sec_1(left_1),
        .descongelar(button_descongelar),
        .palomitas(button_palomitas),
        .mantequilla(button_mantequilla),
        .pizza(button_pizza),
        .state(state),
        .state_finish(state_finish),
        
        .boton_100(boton_100),
        .boton_350(boton_350),
        .boton_700(boton_700)
        
        
    );

    timer(
        .clk_s(clk_s),
        .button_s_60(right_60),
        .button_s_10(center_10),
        .button_s_1(left_1),
        .descongelar(button_descongelar),
        .palomitas(button_palomitas),
        .mantequilla(button_mantequilla),
        .pizza(button_pizza),
        .segundo_60_out(segundo_60_out),
        .segundo_10_out(segundo_10_out),
        .segundo_1_out(segundo_1_out),
        .segundo_descongelar_out(segundo_descongelar_out),
        .segundo_palomitas_out(segundo_palomitas_out),
        .segundo_mantequilla_out(segundo_mantequilla_out),
        .segundo_pizza_out(segundo_pizza_out),
        .state(state),
        .state_finish(state_finish),
        
        .activation_sound(activation_out),
        .finish_sound(finish_sound),
        .start(up_start),
        .cancel(down_cancel),
        
        .display_100(display_100),
        .display_350(display_350),
        .display_700(display_700)
        
    );

    
    sonido_final(
        .clk_s(clk_s),
        .activacion(finish_sound),
        .leds(leds),
        .activacion_out(activacion_out)
    );
    
    
    audio(
        .clk(clk_out),
        .clk_1(clk_400),
        .clk_2(clk_10k),
        .clk_3(clk_1000),
        .state(state),
        .out(aux),
        .aud_sd(aud_sd),
        .activation(activacion_out),
        .buttons(buttons)
    
    );
    
    
    decoder(
        .number(number),
        .clk_out(clk_out),
        .displays(displays),
        .segments(segments),
        
        .segundo_out(segundo_out),
        .minuto_out(minuto_out),
        .hora_out(hora_out),
        
        .segundo_60_out(segundo_60_out),
        .segundo_10_out(segundo_10_out),
        .segundo_1_out (segundo_1_out),
        .segundo_descongelar_out(segundo_descongelar_out),
        .segundo_palomitas_out(segundo_palomitas_out),
        .segundo_mantequilla_out(segundo_mantequilla_out),
        .segundo_pizza_out(segundo_pizza_out),
         
        .state(state_finish),
        
        .display_100(display_100),
        .display_350(display_350),
        .display_700(display_700)
    );
    
    
    always @(posedge clk_out) begin
        number <= (number == 7) ? 0 : number + 1;  // Ciclar de 0 a 5 para los displays
    end

endmodule

