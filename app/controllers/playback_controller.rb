class PlaybackController < ApplicationController
  def show
    @mood = Mood.find(params[:animo])
    @duration = Duration.find(params[:minutos]) if @mood
    @practice = Recommend.call(mood: @mood).main if @duration

    return redirect_to now_path(animo: params[:animo], minutos: params[:minutos]) unless @practice&.playable?

    @script = ScriptCues.call(@practice.script(@duration), timings: @practice.timings(@duration))
  end
end
