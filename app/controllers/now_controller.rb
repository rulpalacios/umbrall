class NowController < ApplicationController
  def show
    @mood = Mood.find(params[:animo])
    @duration = Duration.find(params[:minutos]) if @mood
    @recommendation = Recommend.call(mood: @mood) if @duration
  end
end
