class UsersController < ApplicationController
  skip_before_action :forbid_changes_for_readers, only: %i[edit update], if: :own_account?
  before_action :set_user, only: %i[edit update destroy]

  def index
    @users = User.order(:name, :email_address)
  end

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    assign_role
    if @user.save
      redirect_to users_path, notice: "Usuario creado."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    attrs = user_params
    attrs = attrs.except(:password) if attrs[:password].blank?
    @user.assign_attributes(attrs)
    assign_role
    if @user.save
      redirect_to users_path, notice: "Usuario actualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @user == Current.user
      redirect_to users_path, alert: "No podés eliminar tu propio usuario.", status: :see_other
    else
      @user.destroy
      redirect_to users_path, notice: "Usuario eliminado.", status: :see_other
    end
  end

  private
    def set_user
      @user = User.find(params[:id])
    end

    def own_account?
      params[:id].to_s == Current.user&.id.to_s
    end

    def user_params
      params.require(:user).permit(:name, :email_address, :password)
    end

    # Sólo quien puede editar asigna roles, y nadie cambia el suyo: así la app nunca se queda sin editores.
    def assign_role
      role = params.dig(:user, :role)
      @user.role = role if role.in?(User::ROLES.keys) && can_edit? && @user != Current.user
    end
end
